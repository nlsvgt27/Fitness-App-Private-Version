from typing import List

from app.core.exceptions import NotFoundError
from app.models.common import utcnow
from app.models.workout import WorkoutCreate, WorkoutResponse, WorkoutUpdate
from app.repositories.workout_repository import WorkoutRepository


class WorkoutService:
    def __init__(self, repo: WorkoutRepository):
        self.repo = repo

    async def list_workouts(self) -> List[WorkoutResponse]:
        docs = await self.repo.find_all(sort_field="created_at")
        return [WorkoutResponse(**d) for d in docs]

    async def get_workout(self, workout_id: str) -> WorkoutResponse:
        doc = await self.repo.find_by_id(workout_id)
        if not doc:
            raise NotFoundError("Workout", workout_id)
        return WorkoutResponse(**doc)

    async def create_workout(self, data: WorkoutCreate) -> WorkoutResponse:
        payload = data.model_dump()
        now = utcnow()
        payload["created_at"] = now
        payload["updated_at"] = now
        doc = await self.repo.create(payload)
        return WorkoutResponse(**doc)

    async def update_workout(self, workout_id: str, data: WorkoutUpdate) -> WorkoutResponse:
        payload = data.model_dump(exclude_none=True)
        payload["updated_at"] = utcnow()
        doc = await self.repo.update(workout_id, payload)
        if not doc:
            raise NotFoundError("Workout", workout_id)
        return WorkoutResponse(**doc)

    async def delete_workout(self, workout_id: str) -> None:
        deleted = await self.repo.delete(workout_id)
        if not deleted:
            raise NotFoundError("Workout", workout_id)
