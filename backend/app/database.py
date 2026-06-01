from typing import Optional

from motor.motor_asyncio import AsyncIOMotorClient, AsyncIOMotorDatabase

from app.core.config import settings

_client: Optional[AsyncIOMotorClient] = None


async def connect_db() -> None:
    global _client
    _client = AsyncIOMotorClient(settings.MONGODB_URL)


async def close_db() -> None:
    global _client
    if _client is not None:
        _client.close()
        _client = None


async def get_database() -> AsyncIOMotorDatabase:
    if _client is None:
        # Lazy connect für Tests und Standalone-Aufrufe
        await connect_db()
    assert _client is not None
    return _client[settings.MONGODB_DB]
