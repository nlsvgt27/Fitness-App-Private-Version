"""LangChain-Tools für den Gymbo-Agent.

Spiegeln die MCP-Tools, gehen aber direkt über die Services in-process — kein
HTTP-Roundtrip nötig, da der Agent im selben Backend läuft.
"""
from __future__ import annotations

from datetime import datetime, timezone
from typing import Any, List, Optional

from langchain_core.tools import StructuredTool
from motor.motor_asyncio import AsyncIOMotorDatabase
from pydantic import BaseModel, Field

from app.models.common import MuscleGroup, TrainingGoal
from app.models.exercise import ExerciseCreate, ExerciseUpdate
from app.models.plan import PlanCreate, PlanUpdate
from app.models.progress import ExerciseLog, ProgressCreate, ProgressUpdate, SetLog
from app.models.training_day import (
    ScheduledExercise,
    ScheduledSet,
    TrainingDayCreate,
    TrainingDayUpdate,
)
from app.models.workout import WorkoutCreate, WorkoutUpdate
from app.repositories.exercise_repository import ExerciseRepository
from app.repositories.plan_repository import PlanRepository
from app.repositories.progress_repository import ProgressRepository
from app.repositories.training_day_repository import TrainingDayRepository
from app.repositories.workout_repository import WorkoutRepository
from app.services.exercise_service import ExerciseService
from app.services.plan_service import PlanService
from app.services.progress_service import ProgressService
from app.services.training_day_service import TrainingDayService
from app.services.workout_service import WorkoutService


# ---------- Argument-Schemas (für strukturiertes Tool-Calling) ----------

class _PlanCreateArgs(BaseModel):
    name: str
    goal: str = Field(description="muscle_gain | fat_loss | strength | endurance")
    days_per_week: int = Field(ge=1, le=7)
    workout_ids: List[str] = Field(default_factory=list)


class _PlanUpdateArgs(BaseModel):
    plan_id: str
    name: Optional[str] = None
    goal: Optional[str] = None
    days_per_week: Optional[int] = None
    workout_ids: Optional[List[str]] = None


class _WorkoutCreateArgs(BaseModel):
    name: str
    description: str = ""
    exercise_ids: List[str] = Field(default_factory=list)


class _WorkoutUpdateArgs(BaseModel):
    workout_id: str
    name: Optional[str] = None
    description: Optional[str] = None
    exercise_ids: Optional[List[str]] = None


class _ExerciseCreateArgs(BaseModel):
    name: str
    sets: int = Field(ge=1, le=20)
    reps: int = Field(default=10, ge=1, le=200)
    rest_seconds: int = 90
    default_weight_kg: Optional[float] = Field(default=None, description="Startgewicht-Vorschlag in kg")
    description: str = ""
    image_url: Optional[str] = None
    video_url: Optional[str] = None
    machine: Optional[str] = Field(default=None, description="z.B. 'Smith Machine', 'Cable Row'")
    aids: List[str] = Field(default_factory=list, description="Hilfsmittel: z.B. ['Dumbbell', 'Belt']")
    muscle_groups: List[str] = Field(default_factory=list, description="optional: chest|back|legs|…")


class _ExerciseUpdateArgs(BaseModel):
    exercise_id: str
    name: Optional[str] = None
    sets: Optional[int] = None
    reps: Optional[int] = None
    rest_seconds: Optional[int] = None
    default_weight_kg: Optional[float] = None
    description: Optional[str] = None
    image_url: Optional[str] = None
    video_url: Optional[str] = None
    machine: Optional[str] = None
    aids: Optional[List[str]] = None
    muscle_groups: Optional[List[str]] = None


class _SetLogArgs(BaseModel):
    reps: int
    weight_kg: float
    completed: bool = True


class _ExerciseLogArgs(BaseModel):
    exercise_id: str
    sets: List[_SetLogArgs]


class _LogWorkoutArgs(BaseModel):
    workout_id: str
    duration_minutes: int
    exercise_logs: List[_ExerciseLogArgs]
    notes: str = ""
    date: Optional[str] = Field(None, description="ISO-8601, default: jetzt")


class _IdArg(BaseModel):
    id: str


class _ListProgressArgs(BaseModel):
    workout_id: Optional[str] = None
    limit: int = 30


class _MuscleGroupFilterArgs(BaseModel):
    muscle_group: Optional[str] = None


class _PRArgs(BaseModel):
    exercise_id: Optional[str] = None


# ----- TrainingDay (Wochenplaner) -----

class _ScheduledSetArgs(BaseModel):
    reps: int
    weight_kg: float = 0.0
    completed: bool = False


class _ScheduledExerciseArgs(BaseModel):
    exercise_id: str
    name: str = ""
    sets: List[_ScheduledSetArgs] = Field(default_factory=list)
    notes: str = ""


class _TrainingDayCreateArgs(BaseModel):
    date: str = Field(description="ISO-8601 Datum, z.B. 2026-05-28T10:00:00")
    name: str = ""
    source_workout_id: Optional[str] = None
    exercises: List[_ScheduledExerciseArgs] = Field(default_factory=list)
    notes: str = ""


class _TrainingDayFromWorkoutArgs(BaseModel):
    workout_id: str
    date: str = Field(description="ISO-8601 Datum")


class _TrainingDayUpdateArgs(BaseModel):
    day_id: str
    name: Optional[str] = None
    exercises: Optional[List[_ScheduledExerciseArgs]] = None
    notes: Optional[str] = None
    completed: Optional[bool] = None


class _WeekArgs(BaseModel):
    week_start: Optional[str] = Field(
        default=None,
        description="ISO-8601 Datum innerhalb der Woche; default = aktuelle Woche",
    )


# ---------- Tool-Factory ----------

def build_gymbo_tools(db: AsyncIOMotorDatabase) -> list[StructuredTool]:
    plan_svc = PlanService(PlanRepository(db.plans))
    workout_repo = WorkoutRepository(db.workouts)
    exercise_repo = ExerciseRepository(db.exercises)
    workout_svc = WorkoutService(workout_repo)
    exercise_svc = ExerciseService(exercise_repo)
    progress_svc = ProgressService(ProgressRepository(db.progress))
    training_day_svc = TrainingDayService(
        TrainingDayRepository(db.training_days), workout_repo, exercise_repo
    )

    # ----- Plans -----
    async def _list_plans() -> list[dict]:
        return [p.model_dump(mode="json") for p in await plan_svc.list_plans()]

    async def _get_plan(id: str) -> dict:
        return (await plan_svc.get_plan(id)).model_dump(mode="json")

    async def _create_plan(name: str, goal: str, days_per_week: int, workout_ids: list[str]) -> dict:
        data = PlanCreate(
            name=name,
            goal=TrainingGoal(goal),
            days_per_week=days_per_week,
            workout_ids=workout_ids,
        )
        return (await plan_svc.create_plan(data)).model_dump(mode="json")

    async def _update_plan(
        plan_id: str,
        name: Optional[str] = None,
        goal: Optional[str] = None,
        days_per_week: Optional[int] = None,
        workout_ids: Optional[list[str]] = None,
    ) -> dict:
        data = PlanUpdate(
            name=name,
            goal=TrainingGoal(goal) if goal else None,
            days_per_week=days_per_week,
            workout_ids=workout_ids,
        )
        return (await plan_svc.update_plan(plan_id, data)).model_dump(mode="json")

    async def _delete_plan(id: str) -> dict:
        await plan_svc.delete_plan(id)
        return {"deleted": True, "id": id}

    # ----- Workouts -----
    async def _list_workouts() -> list[dict]:
        return [w.model_dump(mode="json") for w in await workout_svc.list_workouts()]

    async def _get_workout(id: str) -> dict:
        return (await workout_svc.get_workout(id)).model_dump(mode="json")

    async def _create_workout(name: str, description: str = "", exercise_ids: Optional[list[str]] = None) -> dict:
        data = WorkoutCreate(name=name, description=description, exercise_ids=exercise_ids or [])
        return (await workout_svc.create_workout(data)).model_dump(mode="json")

    async def _update_workout(
        workout_id: str,
        name: Optional[str] = None,
        description: Optional[str] = None,
        exercise_ids: Optional[list[str]] = None,
    ) -> dict:
        data = WorkoutUpdate(name=name, description=description, exercise_ids=exercise_ids)
        return (await workout_svc.update_workout(workout_id, data)).model_dump(mode="json")

    async def _delete_workout(id: str) -> dict:
        await workout_svc.delete_workout(id)
        return {"deleted": True, "id": id}

    # ----- Exercises -----
    async def _list_exercises(muscle_group: Optional[str] = None) -> list[dict]:
        mg = MuscleGroup(muscle_group) if muscle_group else None
        return [e.model_dump(mode="json") for e in await exercise_svc.list_exercises(mg)]

    async def _get_exercise(id: str) -> dict:
        return (await exercise_svc.get_exercise(id)).model_dump(mode="json")

    async def _create_exercise(
        name: str,
        sets: int,
        reps: int = 10,
        rest_seconds: int = 90,
        default_weight_kg: Optional[float] = None,
        description: str = "",
        image_url: Optional[str] = None,
        video_url: Optional[str] = None,
        machine: Optional[str] = None,
        aids: Optional[list[str]] = None,
        muscle_groups: Optional[list[str]] = None,
    ) -> dict:
        data = ExerciseCreate(
            name=name,
            sets=sets,
            reps=reps,
            rest_seconds=rest_seconds,
            default_weight_kg=default_weight_kg,
            description=description,
            image_url=image_url,
            video_url=video_url,
            machine=machine,
            aids=aids or [],
            muscle_groups=[MuscleGroup(m) for m in (muscle_groups or [])],
        )
        return (await exercise_svc.create_exercise(data)).model_dump(mode="json")

    async def _update_exercise(
        exercise_id: str,
        name: Optional[str] = None,
        sets: Optional[int] = None,
        reps: Optional[int] = None,
        rest_seconds: Optional[int] = None,
        default_weight_kg: Optional[float] = None,
        description: Optional[str] = None,
        image_url: Optional[str] = None,
        video_url: Optional[str] = None,
        machine: Optional[str] = None,
        aids: Optional[list[str]] = None,
        muscle_groups: Optional[list[str]] = None,
    ) -> dict:
        data = ExerciseUpdate(
            name=name,
            sets=sets,
            reps=reps,
            rest_seconds=rest_seconds,
            default_weight_kg=default_weight_kg,
            description=description,
            image_url=image_url,
            video_url=video_url,
            machine=machine,
            aids=aids,
            muscle_groups=[MuscleGroup(m) for m in muscle_groups] if muscle_groups else None,
        )
        return (await exercise_svc.update_exercise(exercise_id, data)).model_dump(mode="json")

    async def _delete_exercise(id: str) -> dict:
        await exercise_svc.delete_exercise(id)
        return {"deleted": True, "id": id}

    # ----- Progress -----
    async def _list_progress(workout_id: Optional[str] = None, limit: int = 30) -> list[dict]:
        return [p.model_dump(mode="json") for p in await progress_svc.list_progress(workout_id, limit)]

    async def _get_progress(id: str) -> dict:
        return (await progress_svc.get_entry(id)).model_dump(mode="json")

    async def _log_workout(
        workout_id: str,
        duration_minutes: int,
        exercise_logs: list[dict],
        notes: str = "",
        date: Optional[str] = None,
    ) -> dict:
        logs = [
            ExerciseLog(
                exercise_id=el["exercise_id"],
                sets=[SetLog(**s) for s in el.get("sets", [])],
            )
            for el in exercise_logs
        ]
        data = ProgressCreate(
            workout_id=workout_id,
            date=datetime.fromisoformat(date) if date else datetime.now(timezone.utc),
            duration_minutes=duration_minutes,
            exercise_logs=logs,
            notes=notes,
        )
        return (await progress_svc.create_entry(data)).model_dump(mode="json")

    async def _delete_progress(id: str) -> dict:
        await progress_svc.delete_entry(id)
        return {"deleted": True, "id": id}

    async def _get_stats() -> dict:
        return (await progress_svc.compute_stats()).model_dump(mode="json")

    # ----- TrainingDay (Wochenplaner) -----
    async def _list_week(week_start: Optional[str] = None) -> list[dict]:
        anchor = datetime.fromisoformat(week_start) if week_start else None
        days = await training_day_svc.list_week(anchor)
        return [d.model_dump(mode="json") for d in days]

    async def _get_training_day(id: str) -> dict:
        return (await training_day_svc.get(id)).model_dump(mode="json")

    async def _create_training_day(
        date: str,
        name: str = "",
        source_workout_id: Optional[str] = None,
        exercises: Optional[list[dict]] = None,
        notes: str = "",
    ) -> dict:
        scheduled = [
            ScheduledExercise(
                exercise_id=e["exercise_id"],
                name=e.get("name", ""),
                sets=[ScheduledSet(**s) for s in e.get("sets", [])],
                notes=e.get("notes", ""),
            )
            for e in (exercises or [])
        ]
        data = TrainingDayCreate(
            date=datetime.fromisoformat(date),
            name=name,
            source_workout_id=source_workout_id,
            exercises=scheduled,
            notes=notes,
        )
        return (await training_day_svc.create(data)).model_dump(mode="json")

    async def _training_day_from_workout(workout_id: str, date: str) -> dict:
        result = await training_day_svc.create_from_workout(
            workout_id, datetime.fromisoformat(date)
        )
        return result.model_dump(mode="json")

    async def _update_training_day(
        day_id: str,
        name: Optional[str] = None,
        exercises: Optional[list[dict]] = None,
        notes: Optional[str] = None,
        completed: Optional[bool] = None,
    ) -> dict:
        scheduled = None
        if exercises is not None:
            scheduled = [
                ScheduledExercise(
                    exercise_id=e["exercise_id"],
                    name=e.get("name", ""),
                    sets=[ScheduledSet(**s) for s in e.get("sets", [])],
                    notes=e.get("notes", ""),
                )
                for e in exercises
            ]
        data = TrainingDayUpdate(
            name=name, exercises=scheduled, notes=notes, completed=completed
        )
        return (await training_day_svc.update(day_id, data)).model_dump(mode="json")

    async def _delete_training_day(id: str) -> dict:
        await training_day_svc.delete(id)
        return {"deleted": True, "id": id}

    async def _find_personal_records(exercise_id: Optional[str] = None) -> dict:
        entries = await progress_svc.list_progress(limit=500)
        prs: dict[str, dict[str, Any]] = {}
        for entry in entries:
            for ex_log in entry.exercise_logs:
                if exercise_id and ex_log.exercise_id != exercise_id:
                    continue
                for s in ex_log.sets:
                    if not s.completed:
                        continue
                    current = prs.get(ex_log.exercise_id)
                    if not current or s.weight_kg > current["weight_kg"]:
                        prs[ex_log.exercise_id] = {
                            "exercise_id": ex_log.exercise_id,
                            "weight_kg": s.weight_kg,
                            "reps": s.reps,
                            "date": entry.date.isoformat(),
                        }
        return {"personal_records": list(prs.values())}

    return [
        StructuredTool.from_function(
            coroutine=_list_plans, name="list_plans",
            description="Listet alle Trainingspläne."),
        StructuredTool.from_function(
            coroutine=_get_plan, name="get_plan", args_schema=_IdArg,
            description="Liefert einen Trainingsplan per ID."),
        StructuredTool.from_function(
            coroutine=_create_plan, name="create_plan", args_schema=_PlanCreateArgs,
            description="Erstellt einen neuen Trainingsplan."),
        StructuredTool.from_function(
            coroutine=_update_plan, name="update_plan", args_schema=_PlanUpdateArgs,
            description="Aktualisiert Felder eines Plans."),
        StructuredTool.from_function(
            coroutine=_delete_plan, name="delete_plan", args_schema=_IdArg,
            description="Löscht einen Trainingsplan."),

        StructuredTool.from_function(
            coroutine=_list_workouts, name="list_workouts",
            description="Listet alle Workouts."),
        StructuredTool.from_function(
            coroutine=_get_workout, name="get_workout", args_schema=_IdArg,
            description="Liefert ein Workout per ID."),
        StructuredTool.from_function(
            coroutine=_create_workout, name="create_workout", args_schema=_WorkoutCreateArgs,
            description="Erstellt ein neues Workout."),
        StructuredTool.from_function(
            coroutine=_update_workout, name="update_workout", args_schema=_WorkoutUpdateArgs,
            description="Aktualisiert ein Workout."),
        StructuredTool.from_function(
            coroutine=_delete_workout, name="delete_workout", args_schema=_IdArg,
            description="Löscht ein Workout."),

        StructuredTool.from_function(
            coroutine=_list_exercises, name="list_exercises", args_schema=_MuscleGroupFilterArgs,
            description="Listet Übungen, optional gefiltert nach Muskelgruppe."),
        StructuredTool.from_function(
            coroutine=_get_exercise, name="get_exercise", args_schema=_IdArg,
            description="Liefert eine Übung per ID."),
        StructuredTool.from_function(
            coroutine=_create_exercise, name="create_exercise", args_schema=_ExerciseCreateArgs,
            description="Erstellt eine neue Übung."),
        StructuredTool.from_function(
            coroutine=_update_exercise, name="update_exercise", args_schema=_ExerciseUpdateArgs,
            description="Aktualisiert eine Übung."),
        StructuredTool.from_function(
            coroutine=_delete_exercise, name="delete_exercise", args_schema=_IdArg,
            description="Löscht eine Übung."),

        StructuredTool.from_function(
            coroutine=_list_progress, name="list_progress", args_schema=_ListProgressArgs,
            description="Letzte Progress-Einträge, optional nach Workout."),
        StructuredTool.from_function(
            coroutine=_get_progress, name="get_progress", args_schema=_IdArg,
            description="Liefert einen Progress-Eintrag per ID."),
        StructuredTool.from_function(
            coroutine=_log_workout, name="log_workout", args_schema=_LogWorkoutArgs,
            description="Loggt ein absolviertes Workout inkl. Sätze und Gewichte."),
        StructuredTool.from_function(
            coroutine=_delete_progress, name="delete_progress", args_schema=_IdArg,
            description="Löscht einen Progress-Eintrag."),
        StructuredTool.from_function(
            coroutine=_get_stats, name="get_stats",
            description="Aggregierte Statistik: Workouts, Dauer, Volumen, 7/30-Tage-Counts."),
        StructuredTool.from_function(
            coroutine=_find_personal_records, name="find_personal_records", args_schema=_PRArgs,
            description="Personal Records (max. Gewicht pro Übung)."),

        # ----- TrainingDay / Wochenplaner -----
        StructuredTool.from_function(
            coroutine=_list_week, name="list_week", args_schema=_WeekArgs,
            description="Listet alle geplanten Trainingstage einer Woche (Mo–So)."),
        StructuredTool.from_function(
            coroutine=_get_training_day, name="get_training_day", args_schema=_IdArg,
            description="Liefert einen Trainingstag inkl. Übungen und Sätzen."),
        StructuredTool.from_function(
            coroutine=_create_training_day, name="create_training_day", args_schema=_TrainingDayCreateArgs,
            description="Legt einen Trainingstag im Wochenplaner an (manuell, ohne Template)."),
        StructuredTool.from_function(
            coroutine=_training_day_from_workout, name="schedule_workout", args_schema=_TrainingDayFromWorkoutArgs,
            description="Plant ein Workout-Template auf einen konkreten Tag (kopiert Übungen aus dem Template)."),
        StructuredTool.from_function(
            coroutine=_update_training_day, name="update_training_day", args_schema=_TrainingDayUpdateArgs,
            description="Aktualisiert einen Trainingstag: Übungen hinzufügen/entfernen, Sätze loggen, completed setzen."),
        StructuredTool.from_function(
            coroutine=_delete_training_day, name="delete_training_day", args_schema=_IdArg,
            description="Löscht einen Trainingstag aus dem Wochenplaner."),
    ]
