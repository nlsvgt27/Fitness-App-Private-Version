"""MCP-Tools für den Wochenplaner / TrainingDays."""
from datetime import datetime
from typing import Any, Optional

from app.core.backend_client import backend_client


async def list_week(week_start: Optional[str] = None) -> list[dict[str, Any]]:
    """Listet geplante Trainingstage einer Woche (Mo–So).

    week_start: ISO-8601-Datum innerhalb der Woche; default = aktuelle Woche.
    """
    params = {"week_start": week_start} if week_start else None
    return await backend_client.get("/api/v1/training-days", params=params)


async def get_training_day(day_id: str) -> dict[str, Any]:
    """Liefert einen geplanten Trainingstag inkl. Übungen und Sätzen."""
    return await backend_client.get(f"/api/v1/training-days/{day_id}")


async def create_training_day(
    date: str,
    name: str = "",
    source_workout_id: Optional[str] = None,
    exercises: Optional[list[dict[str, Any]]] = None,
    notes: str = "",
) -> dict[str, Any]:
    """Legt einen Trainingstag im Wochenplaner an."""
    return await backend_client.post(
        "/api/v1/training-days",
        json={
            "date": date,
            "name": name,
            "source_workout_id": source_workout_id,
            "exercises": exercises or [],
            "notes": notes,
        },
    )


async def schedule_workout(workout_id: str, date: str) -> dict[str, Any]:
    """Plant ein Workout-Template auf einen konkreten Tag (kopiert Übungen)."""
    return await backend_client.post(
        f"/api/v1/training-days/from-workout?workout_id={workout_id}&date={date}"
    )


async def update_training_day(day_id: str, **fields: Any) -> dict[str, Any]:
    """Aktualisiert Übungen/Notes/completed eines Trainingstags."""
    return await backend_client.put(f"/api/v1/training-days/{day_id}", json=fields)


async def delete_training_day(day_id: str) -> bool:
    """Löscht einen Trainingstag aus dem Wochenplaner."""
    return await backend_client.delete(f"/api/v1/training-days/{day_id}")
