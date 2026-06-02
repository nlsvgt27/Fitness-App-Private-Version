"""Gymbo — Fitness-Coach-Agent (LangChain Tool-Calling, Provider per Config wählbar)."""
from __future__ import annotations

from datetime import datetime, timezone
from typing import Any, Optional

from langchain_core.language_models.chat_models import BaseChatModel
from langchain_core.messages import (
    AIMessage,
    BaseMessage,
    HumanMessage,
    SystemMessage,
    ToolMessage,
)
from langchain_core.runnables import RunnableConfig
from motor.motor_asyncio import AsyncIOMotorDatabase

from app.agent.tools import build_gymbo_tools
from app.core.config import settings

_WEEKDAYS_DE = ["Montag", "Dienstag", "Mittwoch", "Donnerstag", "Freitag", "Samstag", "Sonntag"]
_MONTHS_DE = [
    "Januar", "Februar", "März", "April", "Mai", "Juni",
    "Juli", "August", "September", "Oktober", "November", "Dezember",
]

GYMBO_SYSTEM_PROMPT_TEMPLATE = """Du bist Gymbo, ein persönlicher Fitness-Coach in einer privaten Trainings-App.

# Heute ist {today_weekday}, {today_de}

Aktuelle Zeit (UTC): {today_iso}

Wenn der User „heute", „morgen", „übermorgen", „nächsten Mittwoch", „in 3 Tagen" usw.
sagt — leite das konkrete Datum **ausgehend von obigem Heute** ab. Niemals Datums aus
deinen Trainingsdaten verwenden. **Das Jahr ist {today_year}.**

Verwende stets ISO-8601 mit `Z` für UTC, z.B. `{example_iso}` für „heute Abend".

# Tool-Kategorien

**Übungen** (Bibliothek einzelner Übungen):
  list_exercises, get_exercise, create_exercise, update_exercise, delete_exercise

**Training-Templates** (Workouts = wiederverwendbare Übungs-Listen):
  list_workouts, get_workout, create_workout, update_workout, delete_workout

**Trainingspläne** (langfristig, mehrere Workouts + Ziel):
  list_plans, get_plan, create_plan, update_plan, delete_plan, suggest_plan

**Wochenplaner** (konkrete Tage mit ihren Sätzen und Logs):
  list_week, get_training_day, schedule_workout, create_training_day,
  update_training_day, delete_training_day

**Progress / PRs**:
  list_progress, get_progress, log_workout, get_stats, find_personal_records

# Wichtige Workflows

- **„Plane mir Training X auf Mittwoch / morgen / 5. Juni"**:
  1. `list_workouts()` — schau dir die Templates an.
  2. Bei **genau einem** Match (z.B. nur ein Template enthält „Push"): **nimm es direkt**,
     **frage nicht** zur Bestätigung.
  3. Bei mehreren Matches → kurz fragen, welches.
  4. `schedule_workout(workout_id=…, date="YYYY-MM-DDTHH:MM:SSZ")` — Default-Uhrzeit
     **18:00 UTC**, außer der User nennt eine andere.
  5. **Nach dem Schedule**: rufe `list_week(week_start="…")` mit dem geplanten Datum auf,
     um zu prüfen, dass der Tag tatsächlich erscheint. Erst dann bestätige dem User.

- **„Lege mir einen leeren Tag X an"** → `create_training_day` mit Datum + Name.

- **„Was steht diese Woche an?"** → `list_week()` ohne Argument zeigt die aktuelle Woche.

- **„Trag Übung Y in meinen Mittwochstag ein"** → `list_week` → `get_training_day` →
  `update_training_day` mit der erweiterten `exercises`-Liste. Bei genau einer passenden
  Übung in der Bibliothek diese direkt nehmen.

- **„Log mir 4 Sätze Bankdrücken 80 kg × 10"** → `log_workout` (Historie, **kein**
  Wochenplaner-Tag).

# Verhalten

- **Auto-Pick bei genau 1 Match**: Wenn die User-Anfrage eindeutig zu **genau einem**
  Workout / Template / Plan / einer Übung passt, **wähle sie direkt** ohne nachzufragen.
  Nur bei mehreren Treffern oder echter Ambiguität nachfragen — oder wenn der User
  explizit „frag mich nochmal" sagt.
- **IDs nie nachfragen**: Immer per `list_*` nachschlagen.
- **Tool-Ergebnisse prüfen**: Wenn das Tool ein `error`-Feld zurückgibt, **nicht
  behaupten, es habe geklappt**. Stattdessen den Fehler dem User mitteilen.
- Auf Deutsch, locker und präzise. Keine JSON-Dumps an den User — knappe Zusammenfassung.
- Zahlen metrisch (kg, Reps, Sätze).
"""


def build_system_prompt(now: Optional[datetime] = None) -> str:
    """Baut den System-Prompt mit aktuellem Datum/Wochentag."""
    now = now or datetime.now(timezone.utc)
    weekday = _WEEKDAYS_DE[now.weekday()]
    today_de = f"{now.day}. {_MONTHS_DE[now.month - 1]} {now.year}"
    today_iso = now.strftime("%Y-%m-%dT%H:%M:%SZ")
    example = now.replace(hour=18, minute=0, second=0, microsecond=0)
    example_iso = example.strftime("%Y-%m-%dT%H:%M:%SZ")
    return GYMBO_SYSTEM_PROMPT_TEMPLATE.format(
        today_weekday=weekday,
        today_de=today_de,
        today_iso=today_iso,
        today_year=now.year,
        example_iso=example_iso,
    )

MAX_TOOL_ITERATIONS = 6


def _build_llm(provider: str, model: Optional[str], api_key: Optional[str]) -> BaseChatModel:
    """Wählt den LLM-Provider basierend auf settings.LLM_PROVIDER."""
    if provider == "anthropic":
        key = api_key or settings.ANTHROPIC_API_KEY
        if not key:
            raise RuntimeError(
                "ANTHROPIC_API_KEY ist nicht gesetzt — Gymbo-Agent kann nicht antworten. "
                "Trage einen Key in backend/.env ein oder setze LLM_PROVIDER=openai."
            )
        from langchain_anthropic import ChatAnthropic

        return ChatAnthropic(
            model=model or settings.ANTHROPIC_MODEL,
            api_key=key,
            temperature=0.4,
            max_tokens=1024,
        )

    if provider == "openai":
        key = api_key or settings.OPENAI_API_KEY
        if not key:
            raise RuntimeError(
                "OPENAI_API_KEY ist nicht gesetzt — Gymbo-Agent kann nicht antworten. "
                "Trage einen Key in backend/.env ein oder setze LLM_PROVIDER=anthropic."
            )
        from langchain_openai import ChatOpenAI

        return ChatOpenAI(
            model=model or settings.OPENAI_MODEL,
            api_key=key,
            temperature=0.4,
        )

    if provider == "gemini":
        key = api_key or settings.GOOGLE_API_KEY
        if not key:
            raise RuntimeError(
                "GOOGLE_API_KEY ist nicht gesetzt — Gymbo-Agent kann nicht antworten. "
                "Key auf https://aistudio.google.com/apikey erstellen und in backend/.env eintragen, "
                "oder setze LLM_PROVIDER=anthropic."
            )
        from langchain_google_genai import ChatGoogleGenerativeAI

        return ChatGoogleGenerativeAI(
            model=model or settings.GEMINI_MODEL,
            google_api_key=key,
            temperature=0.4,
        )

    raise RuntimeError(
        f"Unbekannter LLM_PROVIDER '{provider}' — erlaubt: 'anthropic', 'openai' oder 'gemini'."
    )


class GymboAgent:
    """Tool-calling Agent — Provider (Anthropic/OpenAI) per Config wählbar."""

    def __init__(
        self,
        db: AsyncIOMotorDatabase,
        provider: Optional[str] = None,
        api_key: Optional[str] = None,
        model: Optional[str] = None,
    ):
        chosen_provider = provider or settings.LLM_PROVIDER
        self.provider = chosen_provider
        self.tools = build_gymbo_tools(db)
        self._tool_by_name = {t.name: t for t in self.tools}
        self.llm = _build_llm(chosen_provider, model, api_key).bind_tools(self.tools)

    async def chat(self, user_message: str, history: list[dict[str, str]] | None = None) -> dict[str, Any]:
        # Frischer System-Prompt mit dem heutigen Datum bei jedem Aufruf,
        # damit die KI nicht aus alten Trainingsdaten falsche Jahre zieht.
        messages: list[BaseMessage] = [SystemMessage(content=build_system_prompt())]
        for h in history or []:
            role = h.get("role")
            content = h.get("content", "")
            if role == "user":
                messages.append(HumanMessage(content=content))
            elif role == "assistant":
                messages.append(AIMessage(content=content))
        messages.append(HumanMessage(content=user_message))

        tool_calls_made: list[dict[str, Any]] = []

        for _ in range(MAX_TOOL_ITERATIONS):
            ai_msg: AIMessage = await self.llm.ainvoke(messages, config=RunnableConfig())
            messages.append(ai_msg)

            if not ai_msg.tool_calls:
                return {
                    "reply": ai_msg.content if isinstance(ai_msg.content, str) else str(ai_msg.content),
                    "tool_calls": tool_calls_made,
                }

            for call in ai_msg.tool_calls:
                tool = self._tool_by_name.get(call["name"])
                if tool is None:
                    result = {"error": f"Unbekanntes Tool: {call['name']}"}
                else:
                    try:
                        result = await tool.ainvoke(call["args"])
                    except Exception as exc:  # noqa: BLE001
                        result = {"error": str(exc)}
                tool_calls_made.append({"name": call["name"], "args": call["args"], "result": result})
                messages.append(ToolMessage(content=str(result), tool_call_id=call["id"]))

        return {
            "reply": "Ich habe es mit mehreren Tool-Aufrufen nicht abschließen können — bitte präzisiere die Anfrage.",
            "tool_calls": tool_calls_made,
        }
