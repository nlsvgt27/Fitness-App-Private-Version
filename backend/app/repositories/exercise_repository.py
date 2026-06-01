from typing import List, Optional

from app.models.common import MuscleGroup
from app.repositories.base import BaseRepository


class ExerciseRepository(BaseRepository):
    async def find_by_muscle_group(
        self, muscle_group: MuscleGroup, skip: int = 0, limit: int = 100
    ) -> List[dict]:
        return await self.find_all(
            filter_query={"muscle_groups": muscle_group.value},
            skip=skip,
            limit=limit,
        )
