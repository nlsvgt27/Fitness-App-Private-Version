import pytest
from httpx import AsyncClient

from app.core.config import settings


@pytest.mark.asyncio
async def test_chat_503_when_anthropic_provider_lacks_key(client: AsyncClient):
    orig_provider, orig_key = settings.LLM_PROVIDER, settings.ANTHROPIC_API_KEY
    settings.LLM_PROVIDER = "anthropic"
    settings.ANTHROPIC_API_KEY = ""
    try:
        resp = await client.post("/api/v1/chat", json={"message": "hi", "history": []})
        assert resp.status_code == 503
        assert "ANTHROPIC_API_KEY" in resp.text
    finally:
        settings.LLM_PROVIDER, settings.ANTHROPIC_API_KEY = orig_provider, orig_key


@pytest.mark.asyncio
async def test_chat_503_when_openai_provider_lacks_key(client: AsyncClient):
    orig_provider, orig_key = settings.LLM_PROVIDER, settings.OPENAI_API_KEY
    settings.LLM_PROVIDER = "openai"
    settings.OPENAI_API_KEY = ""
    try:
        resp = await client.post("/api/v1/chat", json={"message": "hi", "history": []})
        assert resp.status_code == 503
        assert "OPENAI_API_KEY" in resp.text
    finally:
        settings.LLM_PROVIDER, settings.OPENAI_API_KEY = orig_provider, orig_key


@pytest.mark.asyncio
async def test_chat_503_when_gemini_provider_lacks_key(client: AsyncClient):
    orig_provider, orig_key = settings.LLM_PROVIDER, settings.GOOGLE_API_KEY
    settings.LLM_PROVIDER = "gemini"
    settings.GOOGLE_API_KEY = ""
    try:
        resp = await client.post("/api/v1/chat", json={"message": "hi", "history": []})
        assert resp.status_code == 503
        assert "GOOGLE_API_KEY" in resp.text
    finally:
        settings.LLM_PROVIDER, settings.GOOGLE_API_KEY = orig_provider, orig_key


@pytest.mark.asyncio
async def test_chat_rejects_empty_message(client: AsyncClient):
    resp = await client.post("/api/v1/chat", json={"message": "", "history": []})
    assert resp.status_code == 422
