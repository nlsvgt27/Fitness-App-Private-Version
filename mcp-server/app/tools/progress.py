"""MCP-Tools für Trainings-Fortschritt, Sets/Reps, PRs."""
from datetime import datetime
from typing import Any, Optional

from app.core.backend_client import backend_client


async def list_progress(
    workout_id: Optional[str] = None,
    limit: int = 30,
) -> list[dict[str, Any]]:
    """Listet die letzten Progress-Einträge, optional gefiltert nach Workout."""
    params: dict[str, Any] = {"limit": limit}
    if workout_id:
        params["workout_id"] = workout_id
    return await backend_client.get("/api/v1/progress", params=params)


async def get_progress(progress_id: str) -> dict[str, Any]:
    """Liefert einen einzelnen Progress-Eintrag."""
    return await backend_client.get(f"/api/v1/progress/{progress_id}")


async def log_workout(
    workout_id: str,
    duration_minutes: int,
    exercise_logs: list[dict[str, Any]],
    notes: str = "",
    date: Optional[str] = None,
) -> dict[str, Any]:
    """Loggt ein absolviertes Workout.

    exercise_logs: [{"exercise_id": "...", "sets": [{"reps": 10, "weight_kg": 80.0, "completed": true}, ...]}]
    date: ISO-8601 String, default = jetzt.
    """
    payload = {
        "workout_id": workout_id,
        "date": date or datetime.utcnow().isoformat(),
        "duration_minutes": duration_minutes,
        "exercise_logs": exercise_logs,
        "notes": notes,
    }
    return await backend_client.post("/api/v1/progress", json=payload)


async def update_progress(progress_id: str, **fields: Any) -> dict[str, Any]:
    """Aktualisiert Notes, Dauer oder Logs eines Eintrags."""
    return await backend_client.put(f"/api/v1/progress/{progress_id}", json=fields)


async def delete_progress(progress_id: str) -> bool:
    """Löscht einen Progress-Eintrag."""
    return await backend_client.delete(f"/api/v1/progress/{progress_id}")


async def get_stats() -> dict[str, Any]:
    """Liefert Gesamtstatistik: Workouts, Dauer, Volumen, 7/30-Tage-Counts."""
    return await backend_client.get("/api/v1/progress/stats")


async def find_personal_records(exercise_id: Optional[str] = None) -> dict[str, Any]:
    """Berechnet Personal Records (max. Gewicht pro Übung) über alle geloggten Sets.

    Wenn exercise_id angegeben, nur PR für diese Übung; sonst PRs für alle Übungen.
    """
    entries = await backend_client.get("/api/v1/progress", params={"limit": 500})
    prs: dict[str, dict[str, Any]] = {}
    for entry in entries or []:
        for ex_log in entry.get("exercise_logs", []):
            eid = ex_log.get("exercise_id")
            if not eid or (exercise_id and eid != exercise_id):
                continue
            for s in ex_log.get("sets", []):
                if not s.get("completed", True):
                    continue
                weight = float(s.get("weight_kg", 0.0))
                reps = int(s.get("reps", 0))
                current = prs.get(eid)
                if not current or weight > current["weight_kg"]:
                    prs[eid] = {
                        "exercise_id": eid,
                        "weight_kg": weight,
                        "reps": reps,
                        "date": entry.get("date"),
                    }
    return {"personal_records": list(prs.values())}
