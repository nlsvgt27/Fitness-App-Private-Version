import pytest
from httpx import AsyncClient


@pytest.mark.asyncio
async def test_create_and_get_exercise(client: AsyncClient):
    create = await client.post(
        "/api/v1/exercises",
        json={
            "name": "Kniebeuge",
            "muscle_groups": ["legs", "glutes"],
            "sets": 5,
            "reps": 5,
            "rest_seconds": 180,
            "description": "Tiefe Kniebeuge",
        },
    )
    assert create.status_code == 201
    body = create.json()
    assert body["id"]
    assert body["name"] == "Kniebeuge"
    assert body["sets"] == 5

    get_one = await client.get(f"/api/v1/exercises/{body['id']}")
    assert get_one.status_code == 200
    assert get_one.json()["name"] == "Kniebeuge"


@pytest.mark.asyncio
async def test_list_exercises_filters_by_muscle_group(client: AsyncClient):
    await client.post(
        "/api/v1/exercises",
        json={
            "name": "Klimmzug",
            "muscle_groups": ["back", "biceps"],
            "sets": 4,
            "reps": 8,
            "rest_seconds": 120,
        },
    )
    await client.post(
        "/api/v1/exercises",
        json={
            "name": "Bizeps Curl",
            "muscle_groups": ["biceps"],
            "sets": 3,
            "reps": 12,
            "rest_seconds": 60,
        },
    )

    resp_all = await client.get("/api/v1/exercises")
    assert resp_all.status_code == 200
    assert len(resp_all.json()) == 2

    resp_back = await client.get("/api/v1/exercises", params={"muscle_group": "back"})
    assert resp_back.status_code == 200
    names = {e["name"] for e in resp_back.json()}
    assert names == {"Klimmzug"}


@pytest.mark.asyncio
async def test_update_exercise(client: AsyncClient, sample_exercise: dict):
    resp = await client.put(
        f"/api/v1/exercises/{sample_exercise['id']}",
        json={"sets": 6, "reps": 8},
    )
    assert resp.status_code == 200
    body = resp.json()
    assert body["sets"] == 6
    assert body["reps"] == 8
    assert body["name"] == sample_exercise["name"]


@pytest.mark.asyncio
async def test_delete_exercise(client: AsyncClient, sample_exercise: dict):
    resp = await client.delete(f"/api/v1/exercises/{sample_exercise['id']}")
    assert resp.status_code == 204

    not_found = await client.get(f"/api/v1/exercises/{sample_exercise['id']}")
    assert not_found.status_code == 404


@pytest.mark.asyncio
async def test_create_exercise_validates_input(client: AsyncClient):
    resp = await client.post(
        "/api/v1/exercises",
        json={
            "name": "",
            "muscle_groups": ["chest"],
            "sets": 0,
            "reps": 0,
        },
    )
    assert resp.status_code == 422


@pytest.mark.asyncio
async def test_create_exercise_with_new_fields(client: AsyncClient):
    """Neue Felder: image_url, machine, aids, default_weight_kg, muscle_groups optional."""
    resp = await client.post(
        "/api/v1/exercises",
        json={
            "name": "Bizeps Curls",
            "sets": 4,
            "reps": 12,
            "default_weight_kg": 15.0,
            "description": "Langsam und kontrolliert",
            "image_url": "https://example.com/curl.jpg",
            "machine": "Hammer Strength Curl",
            "aids": ["Dumbbell", "EZ-Bar"],
        },
    )
    assert resp.status_code == 201, resp.text
    body = resp.json()
    assert body["default_weight_kg"] == 15.0
    assert body["machine"] == "Hammer Strength Curl"
    assert body["aids"] == ["Dumbbell", "EZ-Bar"]
    assert body["image_url"] == "https://example.com/curl.jpg"
    assert body["muscle_groups"] == []  # optional, default leer


@pytest.mark.asyncio
async def test_create_exercise_minimal(client: AsyncClient):
    """Nur Pflichtfelder: name + sets. Alles andere optional."""
    resp = await client.post(
        "/api/v1/exercises",
        json={"name": "Bauchpresse", "sets": 3},
    )
    assert resp.status_code == 201
    body = resp.json()
    assert body["reps"] == 10  # Default
    assert body["aids"] == []
    assert body["muscle_groups"] == []
    assert body["machine"] is None
