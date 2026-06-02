"""Thin async HTTP-Client zur FitnessApp Backend API."""
from __future__ import annotations

from typing import Any, Optional

import httpx

from app.core.config import mcp_settings


class BackendClient:
    def __init__(
        self,
        base_url: Optional[str] = None,
        api_key: Optional[str] = None,
        timeout: Optional[float] = None,
    ):
        self.base_url = (base_url or mcp_settings.BACKEND_URL).rstrip("/")
        self.api_key = api_key or mcp_settings.BACKEND_API_KEY
        self.timeout = timeout or mcp_settings.REQUEST_TIMEOUT

    def _client(self) -> httpx.AsyncClient:
        return httpx.AsyncClient(
            base_url=self.base_url,
            headers={"X-API-Key": self.api_key, "Content-Type": "application/json"},
            timeout=self.timeout,
        )

    async def get(self, path: str, params: Optional[dict] = None) -> Any:
        async with self._client() as c:
            r = await c.get(path, params=params)
            r.raise_for_status()
            return r.json() if r.content else None

    async def post(self, path: str, json: Optional[dict] = None) -> Any:
        async with self._client() as c:
            r = await c.post(path, json=json)
            r.raise_for_status()
            return r.json() if r.content else None

    async def put(self, path: str, json: Optional[dict] = None) -> Any:
        async with self._client() as c:
            r = await c.put(path, json=json)
            r.raise_for_status()
            return r.json() if r.content else None

    async def delete(self, path: str) -> bool:
        async with self._client() as c:
            r = await c.delete(path)
            r.raise_for_status()
            return True


backend_client = BackendClient()
