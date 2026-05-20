from datetime import date, datetime

from pydantic import BaseModel


class Brief(BaseModel):
    date: date
    generated_at: datetime
    brief_text: str
    verdict: str


class IngestBrief(BaseModel):
    date: date
    generated_at: datetime | None = None
    brief_text: str
    verdict: str


class DeviceRegistration(BaseModel):
    fcm_token: str
    platform: str | None = None
