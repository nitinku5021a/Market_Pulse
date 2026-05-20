from __future__ import annotations

from typing import Any

from .settings import settings


class Push:
    def __init__(self) -> None:
        self._initialized = False

    def _ensure_initialized(self) -> None:
        if self._initialized:
            return
        if not settings.firebase_service_account_json:
            # Allow running API without push configured.
            self._initialized = True
            return

        import firebase_admin
        from firebase_admin import credentials

        if not firebase_admin._apps:
            cred = credentials.Certificate(settings.firebase_service_account_json)
            firebase_admin.initialize_app(cred)
        self._initialized = True

    def enabled(self) -> bool:
        return bool(settings.firebase_service_account_json)

    def send_topic(self, *, title: str, body: str, data: dict[str, str] | None = None) -> str | None:
        self._ensure_initialized()
        if not self.enabled():
            return None

        from firebase_admin import messaging

        message = messaging.Message(
            topic=settings.fcm_topic,
            notification=messaging.Notification(title=title, body=body),
            data=data or {},
        )
        return messaging.send(message)

    def send_tokens(
        self,
        *,
        title: str,
        body: str,
        tokens: list[str],
        data: dict[str, str] | None = None,
    ) -> Any:
        self._ensure_initialized()
        if not self.enabled():
            return None

        from firebase_admin import messaging

        message = messaging.MulticastMessage(
            tokens=tokens,
            notification=messaging.Notification(title=title, body=body),
            data=data or {},
        )
        return messaging.send_multicast(message)


push = Push()
