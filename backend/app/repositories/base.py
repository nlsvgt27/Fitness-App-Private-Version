from typing import Any, List, Optional

from bson import ObjectId
from bson.errors import InvalidId
from motor.motor_asyncio import AsyncIOMotorCollection

from app.models.common import serialize_doc


class BaseRepository:
    """Generisches CRUD-Repository für MongoDB."""

    def __init__(self, collection: AsyncIOMotorCollection):
        self.collection = collection

    @staticmethod
    def _to_object_id(id_value: str) -> ObjectId:
        try:
            return ObjectId(id_value)
        except (InvalidId, TypeError) as exc:
            raise ValueError(f"Ungültige ID: {id_value}") from exc

    async def find_by_id(self, id_value: str) -> Optional[dict]:
        doc = await self.collection.find_one({"_id": self._to_object_id(id_value)})
        return serialize_doc(doc) if doc else None

    async def find_all(
        self,
        filter_query: Optional[dict] = None,
        skip: int = 0,
        limit: int = 100,
        sort_field: Optional[str] = None,
        sort_direction: int = -1,
    ) -> List[dict]:
        cursor = self.collection.find(filter_query or {}).skip(skip).limit(limit)
        if sort_field:
            cursor = cursor.sort(sort_field, sort_direction)
        docs = await cursor.to_list(length=limit)
        return [serialize_doc(d) for d in docs]

    async def create(self, data: dict) -> dict:
        result = await self.collection.insert_one(data)
        created = await self.collection.find_one({"_id": result.inserted_id})
        return serialize_doc(created)

    async def update(self, id_value: str, data: dict) -> Optional[dict]:
        clean = {k: v for k, v in data.items() if v is not None}
        if not clean:
            return await self.find_by_id(id_value)
        await self.collection.update_one(
            {"_id": self._to_object_id(id_value)},
            {"$set": clean},
        )
        return await self.find_by_id(id_value)

    async def delete(self, id_value: str) -> bool:
        result = await self.collection.delete_one({"_id": self._to_object_id(id_value)})
        return result.deleted_count > 0

    async def count(self, filter_query: Optional[dict] = None) -> int:
        return await self.collection.count_documents(filter_query or {})
