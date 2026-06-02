"""Pytest-Setup: ersetzt MongoDB durch mongomock und liefert einen httpx-Async-Client."""
from __future__ import annotations

from typing import AsyncIterator

import pytest
import pytest_asyncio
from httpx import ASGITransport, AsyncClient
from mongomock_motor import AsyncMongoMockClient

from app.core.config import settings
from app.database import get_database
from app.main import app

TEST_API_KEY = "test-api-key"


@pytest_asyncio.fixture
async def mock_db():
    """Liefert eine frische In-Memory-MongoDB pro Test."""
    client = AsyncMongoMockClient()
    db = client["fitnessapp_test"]
    yield db
    client.close()


@pytest_asyncio.fixture
async def client(mock_db) -> AsyncIterator[AsyncClient]:
    """FastAPI-Client mit überschriebener DB-Dependency und API-Key."""
    settings.API_KEY = TEST_API_KEY

    async def _override_db():
        return mock_db

    app.dependency_overrides[get_database] = _override_db

    transport = ASGITransport(app=app)
    async with AsyncClient(
        transport=transport,
        base_url="http://test",
        headers={"X-API-Key": TEST_API_KEY},
    ) as ac:
        yield ac

    app.dependency_overrides.clear()


@pytest_asyncio.fixture
async def sample_exercise(client: AsyncClient) -> dict:
    resp = await client.post(
        "/api/v1/exercises",
        json={
            "name": "Bankdrücken",
            "muscle_groups": ["chest", "triceps"],
            "sets": 4,
            "reps": 10,
            "rest_seconds": 120,
            "description": "Standard Bankdrücken",
        },
    )
    assert resp.status_code == 201, resp.text
    return resp.json()


@pytest_asyncio.fixture
async def sample_workout(client: AsyncClient, sample_exercise: dict) -> dict:
    resp = await client.post(
        "/api/v1/workouts",
        json={
            "name": "Push Day",
            "description": "Brust, Schultern, Trizeps",
            "exercise_ids": [sample_exercise["id"]],
        },
    )
    assert resp.status_code == 201, resp.text
    return resp.json()


@pytest_asyncio.fixture
async def sample_plan(client: AsyncClient, sample_workout: dict) -> dict:
    resp = await client.post(
        "/api/v1/plans",
        json={
            "name": "Push/Pull/Legs",
            "goal": "muscle_gain",
            "days_per_week": 3,
            "workout_ids": [sample_workout["id"]],
        },
    )
    assert resp.status_code == 201, resp.text
    return resp.json()
