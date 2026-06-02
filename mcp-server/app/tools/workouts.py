"""MCP-Tools rund um Workouts."""
from typing import Any, Optional

from app.core.backend_client import backend_client


async def list_workouts() -> list[dict[str, Any]]:
    """Listet alle Workouts."""
    return await backend_client.get("/api/v1/workouts")


async def get_workout(workout_id: str) -> dict[str, Any]:
    """Liefert ein Workout inkl. Übungs-IDs."""
    return await backend_client.get(f"/api/v1/workouts/{workout_id}")


async def create_workout(
    name: str,
    description: str = "",
    exercise_ids: Optional[list[str]] = None,
) -> dict[str, Any]:
    """Erstellt ein neues Workout."""
    return await backend_client.post(
        "/api/v1/workouts",
        json={
            "name": name,
            "description": description,
            "exercise_ids": exercise_ids or [],
        },
    )


async def update_workout(workout_id: str, **fields: Any) -> dict[str, Any]:
    """Aktualisiert ein Workout (Name, Beschreibung, Übungsliste)."""
    return await backend_client.put(f"/api/v1/workouts/{workout_id}", json=fields)


async def delete_workout(workout_id: str) -> bool:
    """Löscht ein Workout."""
    return await backend_client.delete(f"/api/v1/workouts/{workout_id}")
