from datetime import datetime, timedelta

import pytest
from httpx import AsyncClient


def _progress_payload(workout_id: str, exercise_id: str, date: datetime | None = None) -> dict:
    return {
        "workout_id": workout_id,
        "date": (date or datetime.utcnow()).isoformat(),
        "duration_minutes": 55,
        "exercise_logs": [
            {
                "exercise_id": exercise_id,
                "sets": [
                    {"reps": 10, "weight_kg": 80.0, "completed": True},
                    {"reps": 10, "weight_kg": 80.0, "completed": True},
                    {"reps": 8, "weight_kg": 85.0, "completed": True},
                ],
            }
        ],
        "notes": "Solide Session",
    }


@pytest.mark.asyncio
async def test_create_and_list_progress(client: AsyncClient, sample_workout: dict, sample_exercise: dict):
    resp = await client.post(
        "/api/v1/progress",
        json=_progress_payload(sample_workout["id"], sample_exercise["id"]),
    )
    assert resp.status_code == 201, resp.text
    body = resp.json()
    assert body["duration_minutes"] == 55
    assert len(body["exercise_logs"]) == 1

    listing = await client.get("/api/v1/progress")
    assert listing.status_code == 200
    assert len(listing.json()) == 1


@pytest.mark.asyncio
async def test_filter_progress_by_workout(client: AsyncClient, sample_workout: dict, sample_exercise: dict):
    await client.post(
        "/api/v1/progress",
        json=_progress_payload(sample_workout["id"], sample_exercise["id"]),
    )
    await client.post(
        "/api/v1/progress",
        json=_progress_payload("507f1f77bcf86cd799439011", sample_exercise["id"]),
    )

    resp = await client.get("/api/v1/progress", params={"workout_id": sample_workout["id"]})
    assert resp.status_code == 200
    entries = resp.json()
    assert len(entries) == 1
    assert entries[0]["workout_id"] == sample_workout["id"]


@pytest.mark.asyncio
async def test_progress_stats(client: AsyncClient, sample_workout: dict, sample_exercise: dict):
    now = datetime.utcnow()
    await client.post(
        "/api/v1/progress",
        json=_progress_payload(sample_workout["id"], sample_exercise["id"], date=now),
    )
    await client.post(
        "/api/v1/progress",
        json=_progress_payload(sample_workout["id"], sample_exercise["id"], date=now - timedelta(days=10)),
    )

    resp = await client.get("/api/v1/progress/stats")
    assert resp.status_code == 200
    stats = resp.json()
    assert stats["total_workouts"] == 2
    assert stats["total_duration_minutes"] == 110
    # 2 × (10×80 + 10×80 + 8×85) = 2 × 2280 = 4560
    assert stats["total_volume_kg"] == pytest.approx(4560.0)
    assert stats["workouts_last_7_days"] == 1
    assert stats["workouts_last_30_days"] == 2


@pytest.mark.asyncio
async def test_update_progress_notes(client: AsyncClient, sample_workout: dict, sample_exercise: dict):
    created = await client.post(
        "/api/v1/progress",
        json=_progress_payload(sample_workout["id"], sample_exercise["id"]),
    )
    pid = created.json()["id"]

    resp = await client.put(f"/api/v1/progress/{pid}", json={"notes": "Update"})
    assert resp.status_code == 200
    assert resp.json()["notes"] == "Update"


@pytest.mark.asyncio
async def test_delete_progress(client: AsyncClient, sample_workout: dict, sample_exercise: dict):
    created = await client.post(
        "/api/v1/progress",
        json=_progress_payload(sample_workout["id"], sample_exercise["id"]),
    )
    pid = created.json()["id"]

    delete = await client.delete(f"/api/v1/progress/{pid}")
    assert delete.status_code == 204

    after = await client.get(f"/api/v1/progress/{pid}")
    assert after.status_code == 404
