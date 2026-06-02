import pytest
from httpx import AsyncClient


@pytest.mark.asyncio
async def test_register_device_token(client: AsyncClient):
    resp = await client.post(
        "/api/v1/notifications/register",
        json={"device_token": "a" * 64, "user_label": "iphone-test"},
    )
    assert resp.status_code == 201
    body = resp.json()
    assert body["device_token"] == "a" * 64
    assert body["user_label"] == "iphone-test"


@pytest.mark.asyncio
async def test_register_is_idempotent(client: AsyncClient):
    payload = {"device_token": "b" * 64, "user_label": "iphone"}
    first = await client.post("/api/v1/notifications/register", json=payload)
    second = await client.post("/api/v1/notifications/register", json=payload)
    assert first.status_code == 201
    assert second.status_code == 201
    assert first.json()["id"] == second.json()["id"]


@pytest.mark.asyncio
async def test_unregister_device_token(client: AsyncClient):
    token = "c" * 64
    await client.post("/api/v1/notifications/register", json={"device_token": token})
    resp = await client.delete(
        "/api/v1/notifications/unregister", params={"device_token": token}
    )
    assert resp.status_code == 204


@pytest.mark.asyncio
async def test_schedule_notification_without_apns(client: AsyncClient):
    # Ohne APNS-Konfiguration ist `sent` False – Endpoint sollte aber 202 liefern
    await client.post(
        "/api/v1/notifications/register", json={"device_token": "d" * 64}
    )
    resp = await client.post(
        "/api/v1/notifications/schedule",
        json={
            "title": "Test",
            "body": "Hallo",
            "device_token": "d" * 64,
        },
    )
    assert resp.status_code == 202
    body = resp.json()
    assert body["sent"] is False
