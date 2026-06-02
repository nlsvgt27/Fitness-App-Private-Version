import pytest
from httpx import AsyncClient


@pytest.mark.asyncio
async def test_create_plan(client: AsyncClient, sample_workout: dict):
    resp = await client.post(
        "/api/v1/plans",
        json={
            "name": "Upper/Lower",
            "goal": "strength",
            "days_per_week": 4,
            "workout_ids": [sample_workout["id"]],
        },
    )
    assert resp.status_code == 201
    body = resp.json()
    assert body["name"] == "Upper/Lower"
    assert body["goal"] == "strength"
    assert body["days_per_week"] == 4


@pytest.mark.asyncio
async def test_list_plans(client: AsyncClient, sample_plan: dict):
    resp = await client.get("/api/v1/plans")
    assert resp.status_code == 200
    plans = resp.json()
    assert any(p["id"] == sample_plan["id"] for p in plans)


@pytest.mark.asyncio
async def test_update_plan_goal(client: AsyncClient, sample_plan: dict):
    resp = await client.put(
        f"/api/v1/plans/{sample_plan['id']}",
        json={"goal": "fat_loss", "days_per_week": 5},
    )
    assert resp.status_code == 200
    body = resp.json()
    assert body["goal"] == "fat_loss"
    assert body["days_per_week"] == 5


@pytest.mark.asyncio
async def test_delete_plan(client: AsyncClient, sample_plan: dict):
    resp = await client.delete(f"/api/v1/plans/{sample_plan['id']}")
    assert resp.status_code == 204
    after = await client.get(f"/api/v1/plans/{sample_plan['id']}")
    assert after.status_code == 404


@pytest.mark.asyncio
async def test_create_plan_invalid_goal(client: AsyncClient):
    resp = await client.post(
        "/api/v1/plans",
        json={"name": "X", "goal": "invalid", "days_per_week": 3, "workout_ids": []},
    )
    assert resp.status_code == 422
