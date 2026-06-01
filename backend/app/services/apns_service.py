import logging
from pathlib import Path
from typing import Optional

from app.core.config import settings

logger = logging.getLogger(__name__)


class APNSService:
    """Apple Push Notification Service.

    Lädt apns2 nur dann tatsächlich, wenn ein gültiges Key-File vorhanden ist.
    Ohne Config (Dev-Modus) ist `send_notification` ein No-Op und loggt nur.
    """

    def __init__(self) -> None:
        self._client = None
        self._initialized = False

    def _ensure_client(self) -> Optional[object]:
        if self._initialized:
            return self._client

        self._initialized = True
        key_path = Path(settings.APNS_KEY_PATH)
        if not key_path.exists() or not settings.APNS_KEY_ID or not settings.APNS_TEAM_ID:
            logger.warning("APNS nicht konfiguriert — Notifications werden nur geloggt")
            return None

        try:
            from apns2.client import APNsClient  # type: ignore

            self._client = APNsClient(
                credentials=str(key_path),
                use_sandbox=settings.APNS_USE_SANDBOX,
            )
            logger.info("APNS Client initialisiert (sandbox=%s)", settings.APNS_USE_SANDBOX)
        except Exception as exc:
            logger.error("APNS Initialisierung fehlgeschlagen: %s", exc)
            self._client = None
        return self._client

    async def send_notification(
        self,
        device_token: str,
        title: str,
        body: str,
        data: Optional[dict] = None,
    ) -> bool:
        client = self._ensure_client()
        if client is None:
            logger.info("[APNS noop] %s → %s: %s", device_token[:8], title, body)
            return False

        try:
            from apns2.payload import Payload  # type: ignore

            payload = Payload(
                alert={"title": title, "body": body},
                sound="default",
                badge=1,
                custom=data or {},
            )
            client.send_notification(  # type: ignore[attr-defined]
                token_hex=device_token,
                notification=payload,
                topic=settings.APNS_BUNDLE_ID,
            )
            return True
        except Exception as exc:
            logger.error("APNS Fehler: %s", exc)
            return False


apns_service = APNSService()
