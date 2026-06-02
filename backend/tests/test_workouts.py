import pytest
from httpx import AsyncClient


@pytest.mark.asyncio
async def test_create_and_list_workout(client: AsyncClient, sample_exercise: dict):
    create = await client.post(
        "/api/v1/workouts",
        json={
            "name": "Leg Day",
            "description": "Beine + Glutes",
            "exercise_ids": [sample_exercise["id"]],
        },
    )
    assert create.status_code == 201
    body = create.json()
    assert body["name"] == "Leg Day"
    assert body["exercise_ids"] == [sample_exercise["id"]]

    listing = await client.get("/api/v1/workouts")
    assert listing.status_code == 200
    assert len(listing.json()) == 1


@pytest.mark.asyncio
async def test_update_workout(client: AsyncClient, sample_workout: dict):
    resp = await client.put(
        f"/api/v1/workouts/{sample_workout['id']}",
        json={"description": "Aktualisiert"},
    )
    assert resp.status_code == 200
    assert resp.json()["description"] == "Aktualisiert"


@pytest.mark.asyncio
async def test_get_workout_not_found(client: AsyncClient):
    resp = await client.get("/api/v1/workouts/507f1f77bcf86cd799439011")
    assert resp.status_code == 404


@pytest.mark.asyncio
async def test_delete_workout(client: AsyncClient, sample_workout: dict):
    resp = await client.delete(f"/api/v1/workouts/{sample_workout['id']}")
    assert resp.status_code == 204
