import io

import pytest
from httpx import AsyncClient


@pytest.mark.asyncio
async def test_upload_rejects_non_video(client: AsyncClient):
    files = {"file": ("hello.txt", io.BytesIO(b"not a video"), "text/plain")}
    resp = await client.post("/api/v1/media/upload", files=files)
    assert resp.status_code == 400


@pytest.mark.asyncio
async def test_upload_video_succeeds(client: AsyncClient, tmp_path, monkeypatch):
    from app.services import media_service as ms

    # Upload-Dir auf tmp_path umlenken, damit der Test idempotent ist
    monkeypatch.setattr(ms.media_service, "upload_dir", tmp_path)

    files = {"file": ("clip.mp4", io.BytesIO(b"\x00\x00\x00\x18ftypmp42"), "video/mp4")}
    resp = await client.post("/api/v1/media/upload", files=files)
    assert resp.status_code == 201
    body = resp.json()
    assert body["filename"].endswith(".mp4")
    assert body["url"].startswith("/uploads/")
    assert body["size_bytes"] > 0


@pytest.mark.asyncio
async def test_delete_unknown_video(client: AsyncClient):
    resp = await client.delete("/api/v1/media/does-not-exist.mp4")
    assert resp.status_code == 404
