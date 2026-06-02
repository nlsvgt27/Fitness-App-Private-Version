"""MCP-Tools rund um Übungen (Exercises)."""
from typing import Any, Optional

from app.core.backend_client import backend_client


async def list_exercises(muscle_group: Optional[str] = None) -> list[dict[str, Any]]:
    """Listet alle Übungen, optional gefiltert nach Muskelgruppe."""
    params = {"muscle_group": muscle_group} if muscle_group else None
    return await backend_client.get("/api/v1/exercises", params=params)


async def get_exercise(exercise_id: str) -> dict[str, Any]:
    """Liefert Details einer einzelnen Übung."""
    return await backend_client.get(f"/api/v1/exercises/{exercise_id}")


async def create_exercise(
    name: str,
    muscle_groups: list[str],
    sets: int,
    reps: int,
    rest_seconds: int = 90,
    description: str = "",
    video_url: Optional[str] = None,
) -> dict[str, Any]:
    """Legt eine neue Übung an."""
    payload = {
        "name": name,
        "muscle_groups": muscle_groups,
        "sets": sets,
        "reps": reps,
        "rest_seconds": rest_seconds,
        "description": description,
    }
    if video_url:
        payload["video_url"] = video_url
    return await backend_client.post("/api/v1/exercises", json=payload)


async def update_exercise(exercise_id: str, **fields: Any) -> dict[str, Any]:
    """Aktualisiert beliebige Felder einer Übung."""
    return await backend_client.put(f"/api/v1/exercises/{exercise_id}", json=fields)


async def delete_exercise(exercise_id: str) -> bool:
    """Löscht eine Übung."""
    return await backend_client.delete(f"/api/v1/exercises/{exercise_id}")
