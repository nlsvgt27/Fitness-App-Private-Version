from datetime import datetime, timedelta
from typing import List, Optional

from app.core.exceptions import NotFoundError
from app.models.common import utcnow
from app.models.training_day import (
    ScheduledExercise,
    TrainingDayCreate,
    TrainingDayResponse,
    TrainingDayUpdate,
)
from app.repositories.exercise_repository import ExerciseRepository
from app.repositories.training_day_repository import TrainingDayRepository
from app.repositories.workout_repository import WorkoutRepository


def _start_of_week(d: datetime) -> datetime:
    monday = d - timedelta(days=d.weekday())
    return monday.replace(hour=0, minute=0, second=0, microsecond=0)


class TrainingDayService:
    def __init__(
        self,
        repo: TrainingDayRepository,
        workout_repo: WorkoutRepository,
        exercise_repo: ExerciseRepository,
    ):
        self.repo = repo
        self.workout_repo = workout_repo
        self.exercise_repo = exercise_repo

    async def list_in_range(self, start: datetime, end: datetime) -> List[TrainingDayResponse]:
        docs = await self.repo.find_in_range(start, end)
        return [TrainingDayResponse(**d) for d in docs]

    async def list_week(self, week_start: Optional[datetime] = None) -> List[TrainingDayResponse]:
        anchor = week_start or utcnow()
        monday = _start_of_week(anchor)
        next_monday = monday + timedelta(days=7)
        return await self.list_in_range(monday, next_monday)

    async def get(self, day_id: str) -> TrainingDayResponse:
        doc = await self.repo.find_by_id(day_id)
        if not doc:
            raise NotFoundError("TrainingDay", day_id)
        return TrainingDayResponse(**doc)

    async def create(self, data: TrainingDayCreate) -> TrainingDayResponse:
        payload = data.model_dump()
        now = utcnow()
        payload["created_at"] = now
        payload["updated_at"] = now
        doc = await self.repo.create(payload)
        return TrainingDayResponse(**doc)

    async def create_from_workout(
        self, workout_id: str, date: datetime
    ) -> TrainingDayResponse:
        """Materialisiert ein Workout-Template als TrainingDay an einem konkreten Tag."""
        workout = await self.workout_repo.find_by_id(workout_id)
        if not workout:
            raise NotFoundError("Workout", workout_id)

        scheduled: List[ScheduledExercise] = []
        for ex_id in workout.get("exercise_ids", []):
            ex_doc = await self.exercise_repo.find_by_id(ex_id)
            if not ex_doc:
                continue
            sets_count = int(ex_doc.get("sets", 3))
            default_reps = int(ex_doc.get("reps", 10))
            default_weight = float(ex_doc.get("default_weight_kg") or 0.0)
            scheduled.append(
                ScheduledExercise(
                    exercise_id=ex_id,
                    name=ex_doc.get("name", ""),
                    sets=[
                        {"reps": default_reps, "weight_kg": default_weight, "completed": False}
                        for _ in range(sets_count)
                    ],
                )
            )

        return await self.create(
            TrainingDayCreate(
                date=date,
                name=workout.get("name", ""),
                source_workout_id=workout_id,
                exercises=scheduled,
            )
        )

    async def update(self, day_id: str, data: TrainingDayUpdate) -> TrainingDayResponse:
        payload = data.model_dump(exclude_none=True)
        payload["updated_at"] = utcnow()
        doc = await self.repo.update(day_id, payload)
        if not doc:
            raise NotFoundError("TrainingDay", day_id)
        return TrainingDayResponse(**doc)

    async def delete(self, day_id: str) -> None:
        deleted = await self.repo.delete(day_id)
        if not deleted:
            raise NotFoundError("TrainingDay", day_id)
