from typing import List, Optional

from app.core.exceptions import NotFoundError
from app.models.common import MuscleGroup, utcnow
from app.models.exercise import ExerciseCreate, ExerciseResponse, ExerciseUpdate
from app.repositories.exercise_repository import ExerciseRepository


class ExerciseService:
    def __init__(self, repo: ExerciseRepository):
        self.repo = repo

    async def list_exercises(self, muscle_group: Optional[MuscleGroup] = None) -> List[ExerciseResponse]:
        if muscle_group is not None:
            docs = await self.repo.find_by_muscle_group(muscle_group)
        else:
            docs = await self.repo.find_all(sort_field="created_at")
        return [ExerciseResponse(**d) for d in docs]

    async def get_exercise(self, exercise_id: str) -> ExerciseResponse:
        doc = await self.repo.find_by_id(exercise_id)
        if not doc:
            raise NotFoundError("Exercise", exercise_id)
        return ExerciseResponse(**doc)

    async def create_exercise(self, data: ExerciseCreate) -> ExerciseResponse:
        payload = data.model_dump()
        now = utcnow()
        payload["created_at"] = now
        payload["updated_at"] = now
        doc = await self.repo.create(payload)
        return ExerciseResponse(**doc)

    async def update_exercise(self, exercise_id: str, data: ExerciseUpdate) -> ExerciseResponse:
        payload = data.model_dump(exclude_none=True)
        payload["updated_at"] = utcnow()
        doc = await self.repo.update(exercise_id, payload)
        if not doc:
            raise NotFoundError("Exercise", exercise_id)
        return ExerciseResponse(**doc)

    async def delete_exercise(self, exercise_id: str) -> None:
        deleted = await self.repo.delete(exercise_id)
        if not deleted:
            raise NotFoundError("Exercise", exercise_id)
