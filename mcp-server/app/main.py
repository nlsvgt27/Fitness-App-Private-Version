"""FitnessApp MCP-Server.

Exponiert Tools, Resources und Prompts, die Trainingsdaten der FitnessApp über
die Backend-REST-API lesen und schreiben können.

Start (stdio): python -m app.main
"""
from __future__ import annotations

from mcp.server.fastmcp import FastMCP

from app.prompts.coach import GYMBO_SYSTEM_PROMPT
from app.resources.overview import training_overview
from app.tools import exercises as exercise_tools
from app.tools import plans as plan_tools
from app.tools import progress as progress_tools
from app.tools import training_days as training_day_tools
from app.tools import workouts as workout_tools

mcp = FastMCP("fitnessapp")


# ---------- Plans ----------
mcp.tool()(plan_tools.list_plans)
mcp.tool()(plan_tools.get_plan)
mcp.tool()(plan_tools.create_plan)
mcp.tool()(plan_tools.update_plan)
mcp.tool()(plan_tools.delete_plan)
mcp.tool()(plan_tools.suggest_plan)

# ---------- Workouts ----------
mcp.tool()(workout_tools.list_workouts)
mcp.tool()(workout_tools.get_workout)
mcp.tool()(workout_tools.create_workout)
mcp.tool()(workout_tools.update_workout)
mcp.tool()(workout_tools.delete_workout)

# ---------- Exercises ----------
mcp.tool()(exercise_tools.list_exercises)
mcp.tool()(exercise_tools.get_exercise)
mcp.tool()(exercise_tools.create_exercise)
mcp.tool()(exercise_tools.update_exercise)
mcp.tool()(exercise_tools.delete_exercise)

# ---------- Progress / PRs ----------
mcp.tool()(progress_tools.list_progress)
mcp.tool()(progress_tools.get_progress)
mcp.tool()(progress_tools.log_workout)
mcp.tool()(progress_tools.update_progress)
mcp.tool()(progress_tools.delete_progress)
mcp.tool()(progress_tools.get_stats)
mcp.tool()(progress_tools.find_personal_records)

# ---------- TrainingDays (Wochenplaner) ----------
mcp.tool()(training_day_tools.list_week)
mcp.tool()(training_day_tools.get_training_day)
mcp.tool()(training_day_tools.create_training_day)
mcp.tool()(training_day_tools.schedule_workout)
mcp.tool()(training_day_tools.update_training_day)
mcp.tool()(training_day_tools.delete_training_day)


# ---------- Resources ----------
@mcp.resource("fitness://overview")
async def overview_resource() -> dict:
    """Aggregierter Trainingsstand des Users (Pläne, Workouts, letzte Logs, Stats)."""
    return await training_overview()


# ---------- Prompts ----------
@mcp.prompt()
def gymbo_system() -> str:
    """System-Prompt für den Gymbo-Coach-Agent."""
    return GYMBO_SYSTEM_PROMPT


if __name__ == "__main__":
    mcp.run()
