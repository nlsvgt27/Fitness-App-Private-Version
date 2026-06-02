from datetime import datetime, timedelta

import pytest
from httpx import AsyncClient


def _iso(d: datetime) -> str:
    return d.isoformat()


@pytest.mark.asyncio
async def test_create_training_day_manually(client: AsyncClient, sample_exercise: dict):
    today = datetime.utcnow().replace(hour=10, minute=0, second=0, microsecond=0)
    resp = await client.post(
        "/api/v1/training-days",
        json={
            "date": _iso(today),
            "name": "Push Day",
            "exercises": [
                {
                    "exercise_id": sample_exercise["id"],
                    "name": sample_exercise["name"],
                    "sets": [
                        {"reps": 10, "weight_kg": 80.0, "completed": False},
                        {"reps": 10, "weight_kg": 80.0, "completed": False},
                    ],
                }
            ],
        },
    )
    assert resp.status_code == 201, resp.text
    body = resp.json()
    assert body["name"] == "Push Day"
    assert len(body["exercises"]) == 1
    assert len(body["exercises"][0]["sets"]) == 2


@pytest.mark.asyncio
async def test_schedule_from_workout_template(
    client: AsyncClient, sample_workout: dict, sample_exercise: dict
):
    """Workout-Template materialisieren — Sätze werden aus Exercise-Defaults gefüllt."""
    when = datetime.utcnow().replace(hour=9, minute=0, second=0, microsecond=0)
    resp = await client.post(
        "/api/v1/training-days/from-workout",
        params={"workout_id": sample_workout["id"], "date": _iso(when)},
    )
    assert resp.status_code == 201, resp.text
    body = resp.json()
    assert body["source_workout_id"] == sample_workout["id"]
    assert body["name"] == sample_workout["name"]
    assert len(body["exercises"]) == 1
    ex = body["exercises"][0]
    # Snapshot des Namens
    assert ex["name"] == sample_exercise["name"]
    # Sätze entsprechen sets-Count des Exercise-Templates (Fixture sets=4)
    assert len(ex["sets"]) == 4
    assert all(s["completed"] is False for s in ex["sets"])


@pytest.mark.asyncio
async def test_list_week_filters_to_current_week(
    client: AsyncClient, sample_exercise: dict
):
    now = datetime.utcnow()
    last_week = now - timedelta(days=8)
    # Tag in dieser Woche
    await client.post(
        "/api/v1/training-days",
        json={"date": _iso(now), "name": "Heute"},
    )
    # Tag in der Vorwoche
    await client.post(
        "/api/v1/training-days",
        json={"date": _iso(last_week), "name": "Vorwoche"},
    )

    resp = await client.get("/api/v1/training-days")
    assert resp.status_code == 200
    days = resp.json()
    names = {d["name"] for d in days}
    assert "Heute" in names
    assert "Vorwoche" not in names


@pytest.mark.asyncio
async def test_update_training_day_replaces_exercises(
    client: AsyncClient, sample_exercise: dict
):
    create = await client.post(
        "/api/v1/training-days",
        json={"date": _iso(datetime.utcnow()), "name": "Day"},
    )
    day_id = create.json()["id"]

    resp = await client.put(
        f"/api/v1/training-days/{day_id}",
        json={
            "exercises": [
                {
                    "exercise_id": sample_exercise["id"],
                    "name": "Custom Exercise",
                    "sets": [
                        {"reps": 8, "weight_kg": 90.0, "completed": True},
                    ],
                }
            ],
            "completed": True,
        },
    )
    assert resp.status_code == 200
    body = resp.json()
    assert body["completed"] is True
    assert len(body["exercises"]) == 1
    assert body["exercises"][0]["sets"][0]["completed"] is True


@pytest.mark.asyncio
async def test_delete_training_day(client: AsyncClient):
    create = await client.post(
        "/api/v1/training-days",
        json={"date": _iso(datetime.utcnow()), "name": "Tmp"},
    )
    day_id = create.json()["id"]
    delete = await client.delete(f"/api/v1/training-days/{day_id}")
    assert delete.status_code == 204
    after = await client.get(f"/api/v1/training-days/{day_id}")
    assert after.status_code == 404
