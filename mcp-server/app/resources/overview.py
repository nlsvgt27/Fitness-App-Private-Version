"""MCP-Resources: liefern eine konsolidierte Übersicht über den User-Trainingsstand."""
from typing import Any

from app.core.backend_client import backend_client


async def training_overview() -> dict[str, Any]:
    """Aggregierte Sicht: aktive Pläne, Workouts, letzte 5 Progress-Einträge, Stats."""
    plans = await backend_client.get("/api/v1/plans") or []
    workouts = await backend_client.get("/api/v1/workouts") or []
    recent_progress = await backend_client.get("/api/v1/progress", params={"limit": 5}) or []
    stats = await backend_client.get("/api/v1/progress/stats") or {}

    return {
        "plans": plans,
        "workouts": workouts,
        "recent_progress": recent_progress,
        "stats": stats,
    }
