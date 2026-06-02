"""MCP-Tools für Trainingspläne / Wochenpläne."""
from typing import Any, Optional

from app.core.backend_client import backend_client


async def list_plans() -> list[dict[str, Any]]:
    """Listet alle Trainingspläne."""
    return await backend_client.get("/api/v1/plans")


async def get_plan(plan_id: str) -> dict[str, Any]:
    """Liefert einen Plan mit Workout-IDs."""
    return await backend_client.get(f"/api/v1/plans/{plan_id}")


async def create_plan(
    name: str,
    goal: str,
    days_per_week: int,
    workout_ids: Optional[list[str]] = None,
) -> dict[str, Any]:
    """Erstellt einen neuen Trainingsplan.

    goal: einer von muscle_gain | fat_loss | strength | endurance
    """
    return await backend_client.post(
        "/api/v1/plans",
        json={
            "name": name,
            "goal": goal,
            "days_per_week": days_per_week,
            "workout_ids": workout_ids or [],
        },
    )


async def update_plan(plan_id: str, **fields: Any) -> dict[str, Any]:
    """Aktualisiert Plan-Felder."""
    return await backend_client.put(f"/api/v1/plans/{plan_id}", json=fields)


async def delete_plan(plan_id: str) -> bool:
    """Löscht einen Plan."""
    return await backend_client.delete(f"/api/v1/plans/{plan_id}")


async def suggest_plan(goal: str, days_per_week: int) -> dict[str, Any]:
    """Schlägt ein Plan-Skelett vor (heuristisch, ohne DB-Schreibvorgang).

    Reine Vorlage — der Agent kann sie anpassen und dann via create_plan persistieren.
    """
    split_by_days = {
        2: ["Upper", "Lower"],
        3: ["Push", "Pull", "Legs"],
        4: ["Upper A", "Lower A", "Upper B", "Lower B"],
        5: ["Push", "Pull", "Legs", "Upper", "Lower"],
        6: ["Push A", "Pull A", "Legs A", "Push B", "Pull B", "Legs B"],
    }
    days = split_by_days.get(days_per_week, ["Ganzkörper"] * days_per_week)
    return {
        "name": f"{goal.title()}-Plan {days_per_week}er Split",
        "goal": goal,
        "days_per_week": days_per_week,
        "split": days,
        "hinweis": "Workouts via create_workout anlegen und IDs in create_plan übergeben.",
    }
