from typing import List, Literal, Optional

import anthropic
import openai
from fastapi import APIRouter, Depends, HTTPException, status
from motor.motor_asyncio import AsyncIOMotorDatabase
from pydantic import BaseModel, Field

# Google API-Fehler sind separate Exception-Klassen. Optional importieren —
# wenn der Gemini-Stack nicht installiert ist, läuft das Backend trotzdem.
try:
    from google.api_core import exceptions as google_exceptions  # type: ignore
    _HAVE_GOOGLE = True
except ImportError:
    google_exceptions = None  # type: ignore
    _HAVE_GOOGLE = False

from app.agent.gymbo import GymboAgent
from app.core.security import require_api_key
from app.database import get_database

router = APIRouter(prefix="/chat", tags=["chat"], dependencies=[Depends(require_api_key)])


class ChatTurn(BaseModel):
    role: Literal["user", "assistant"]
    content: str


class ChatRequest(BaseModel):
    message: str = Field(..., min_length=1, max_length=4000)
    history: List[ChatTurn] = Field(default_factory=list)


class ToolCallTrace(BaseModel):
    name: str
    args: dict
    result: Optional[object] = None


class ChatResponse(BaseModel):
    reply: str
    tool_calls: List[ToolCallTrace] = Field(default_factory=list)


def _handle_provider_error(exc: Exception) -> HTTPException:
    """Mappt Provider-spezifische Fehler (Anthropic & OpenAI) auf HTTP-Statuscodes."""
    # --- Anthropic ---
    if isinstance(exc, anthropic.AuthenticationError):
        return HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail="ANTHROPIC_API_KEY ist ungültig — auf console.anthropic.com prüfen.",
        )
    if isinstance(exc, anthropic.BadRequestError):
        msg = str(exc)
        if "credit balance" in msg.lower():
            detail = (
                "Anthropic-Guthaben aufgebraucht. Bitte auf "
                "https://console.anthropic.com/settings/billing aufladen."
            )
        else:
            detail = f"Anthropic API hat die Anfrage abgelehnt: {msg}"
        return HTTPException(status_code=status.HTTP_502_BAD_GATEWAY, detail=detail)
    if isinstance(exc, anthropic.RateLimitError):
        return HTTPException(
            status_code=status.HTTP_429_TOO_MANY_REQUESTS,
            detail="Anthropic Rate-Limit erreicht — kurz warten und erneut versuchen.",
        )
    if isinstance(exc, anthropic.APIError):
        return HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail=f"Anthropic API Fehler: {exc}",
        )

    # --- OpenAI ---
    if isinstance(exc, openai.AuthenticationError):
        return HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail="OPENAI_API_KEY ist ungültig — auf platform.openai.com prüfen.",
        )
    if isinstance(exc, openai.BadRequestError):
        msg = str(exc)
        if "insufficient_quota" in msg.lower() or "billing" in msg.lower():
            detail = (
                "OpenAI-Guthaben aufgebraucht. Bitte auf "
                "https://platform.openai.com/account/billing aufladen."
            )
        else:
            detail = f"OpenAI API hat die Anfrage abgelehnt: {msg}"
        return HTTPException(status_code=status.HTTP_502_BAD_GATEWAY, detail=detail)
    if isinstance(exc, openai.RateLimitError):
        return HTTPException(
            status_code=status.HTTP_429_TOO_MANY_REQUESTS,
            detail="OpenAI Rate-Limit erreicht — kurz warten und erneut versuchen.",
        )
    if isinstance(exc, openai.APIError):
        return HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail=f"OpenAI API Fehler: {exc}",
        )

    # --- Google Gemini ---
    if _HAVE_GOOGLE and google_exceptions is not None:
        if isinstance(exc, (google_exceptions.Unauthenticated, google_exceptions.PermissionDenied)):
            return HTTPException(
                status_code=status.HTTP_502_BAD_GATEWAY,
                detail="GOOGLE_API_KEY ist ungültig oder hat keinen Zugriff auf das gewählte Modell — "
                       "Key auf https://aistudio.google.com/apikey prüfen.",
            )
        if isinstance(exc, google_exceptions.ResourceExhausted):
            return HTTPException(
                status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                detail="Gemini Free-Tier Rate-Limit erreicht (15 req/min, 1500 req/Tag bei Flash). "
                       "Kurz warten oder Modell wechseln.",
            )
        if isinstance(exc, google_exceptions.InvalidArgument):
            return HTTPException(
                status_code=status.HTTP_502_BAD_GATEWAY,
                detail=f"Gemini hat die Anfrage abgelehnt: {exc}",
            )
        if isinstance(exc, google_exceptions.GoogleAPIError):
            return HTTPException(
                status_code=status.HTTP_502_BAD_GATEWAY,
                detail=f"Gemini API Fehler: {exc}",
            )

    return HTTPException(
        status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
        detail=f"Unerwarteter Agent-Fehler: {exc}",
    )


@router.post("", response_model=ChatResponse)
async def chat_with_gymbo(
    payload: ChatRequest,
    db: AsyncIOMotorDatabase = Depends(get_database),
) -> ChatResponse:
    try:
        agent = GymboAgent(db)
    except RuntimeError as exc:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE, detail=str(exc)
        ) from exc

    # Tuple of exception bases — Google nur einschließen, wenn installiert.
    catchable: tuple[type[BaseException], ...] = (anthropic.APIError, openai.APIError)
    if _HAVE_GOOGLE and google_exceptions is not None:
        catchable = (*catchable, google_exceptions.GoogleAPIError)

    try:
        result = await agent.chat(
            user_message=payload.message,
            history=[t.model_dump() for t in payload.history],
        )
    except catchable as exc:
        raise _handle_provider_error(exc) from exc

    return ChatResponse(**result)
