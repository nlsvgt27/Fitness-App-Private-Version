from datetime import datetime
from typing import List

from app.repositories.base import BaseRepository


class TrainingDayRepository(BaseRepository):
    async def find_in_range(self, start: datetime, end: datetime) -> List[dict]:
        return await self.find_all(
            filter_query={"date": {"$gte": start, "$lt": end}},
            limit=200,
            sort_field="date",
            sort_direction=1,
        )

    async def find_by_date(self, day_start: datetime, day_end: datetime) -> List[dict]:
        return await self.find_in_range(day_start, day_end)
