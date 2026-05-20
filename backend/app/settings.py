import os

from pydantic import BaseModel


class Settings(BaseModel):
    database_url: str = os.getenv(
        "DATABASE_URL",
        "postgresql://postgres:postgres@localhost:5432/market_pulse",
    )
    ingest_api_key: str = os.getenv("INGEST_API_KEY", "")
    fcm_topic: str = os.getenv("FCM_TOPIC", "morning-briefs")
    firebase_service_account_json: str = os.getenv("FIREBASE_SERVICE_ACCOUNT_JSON", "")


settings = Settings()
