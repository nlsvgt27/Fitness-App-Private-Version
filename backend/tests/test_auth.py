import pytest
from httpx import AsyncClient


@pytest.mark.asyncio
async def test_missing_api_key_rejected(client: AsyncClient):
    resp = await client.get("/api/v1/plans", headers={"X-API-Key": ""})
    assert resp.status_code == 401


@pytest.mark.asyncio
async def test_wrong_api_key_rejected(client: AsyncClient):
    resp = await client.get("/api/v1/plans", headers={"X-API-Key": "wrong-key"})
    assert resp.status_code == 401


@pytest.mark.asyncio
async def test_health_works_without_api_key(client: AsyncClient):
    resp = await client.get("/health", headers={"X-API-Key": ""})
    assert resp.status_code == 200
