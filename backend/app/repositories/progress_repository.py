from datetime import datetime, timedelta
from typing import List, Optional

from app.repositories.base import BaseRepository


class ProgressRepository(BaseRepository):
    async def find_by_workout(self, workout_id: str, limit: int = 30) -> List[dict]:
        return await self.find_all(
            filter_query={"workout_id": workout_id},
            limit=limit,
            sort_field="date",
            sort_direction=-1,
        )

    async def count_since(self, since: datetime) -> int:
        return await self.count({"date": {"$gte": since}})

    async def aggregate_stats(self) -> dict:
        pipeline = [
            {
                "$group": {
                    "_id": None,
                    "total_workouts": {"$sum": 1},
                    "total_duration": {"$sum": "$duration_minutes"},
                }
            }
        ]
        result = await self.collection.aggregate(pipeline).to_list(length=1)
        return result[0] if result else {"total_workouts": 0, "total_duration": 0}
