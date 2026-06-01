from datetime import timedelta
from typing import List, Optional

from app.core.exceptions import NotFoundError
from app.models.common import utcnow
from app.models.progress import (
    ProgressCreate,
    ProgressResponse,
    ProgressStats,
    ProgressUpdate,
)
from app.repositories.progress_repository import ProgressRepository


class ProgressService:
    def __init__(self, repo: ProgressRepository):
        self.repo = repo

    async def list_progress(
        self, workout_id: Optional[str] = None, limit: int = 30
    ) -> List[ProgressResponse]:
        if workout_id:
            docs = await self.repo.find_by_workout(workout_id, limit=limit)
        else:
            docs = await self.repo.find_all(
                limit=limit, sort_field="date", sort_direction=-1
            )
        return [ProgressResponse(**d) for d in docs]

    async def get_entry(self, progress_id: str) -> ProgressResponse:
        doc = await self.repo.find_by_id(progress_id)
        if not doc:
            raise NotFoundError("Progress", progress_id)
        return ProgressResponse(**doc)

    async def create_entry(self, data: ProgressCreate) -> ProgressResponse:
        payload = data.model_dump()
        payload["created_at"] = utcnow()
        doc = await self.repo.create(payload)
        return ProgressResponse(**doc)

    async def update_entry(self, progress_id: str, data: ProgressUpdate) -> ProgressResponse:
        payload = data.model_dump(exclude_none=True)
        doc = await self.repo.update(progress_id, payload)
        if not doc:
            raise NotFoundError("Progress", progress_id)
        return ProgressResponse(**doc)

    async def delete_entry(self, progress_id: str) -> None:
        deleted = await self.repo.delete(progress_id)
        if not deleted:
            raise NotFoundError("Progress", progress_id)

    async def compute_stats(self) -> ProgressStats:
        now = utcnow()
        agg = await self.repo.aggregate_stats()
        last_7 = await self.repo.count_since(now - timedelta(days=7))
        last_30 = await self.repo.count_since(now - timedelta(days=30))

        # Volumen aufsummieren (Reps × Gewicht über alle Sets aller Einträge)
        total_volume = 0.0
        cursor = self.repo.collection.find({}, {"exercise_logs": 1})
        async for doc in cursor:
            for ex_log in doc.get("exercise_logs", []):
                for s in ex_log.get("sets", []):
                    if s.get("completed", True):
                        total_volume += float(s.get("reps", 0)) * float(s.get("weight_kg", 0))

        return ProgressStats(
            total_workouts=int(agg.get("total_workouts", 0)),
            total_duration_minutes=int(agg.get("total_duration", 0)),
            total_volume_kg=round(total_volume, 2),
            workouts_last_7_days=last_7,
            workouts_last_30_days=last_30,
        )
