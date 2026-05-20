from __future__ import annotations

from datetime import datetime, timezone

from fastapi import FastAPI, HTTPException, Path, Query
from fastapi import Header

from .db import db
from .models import Brief, DeviceRegistration, IngestBrief
from .push import push
from .settings import settings

app = FastAPI(title="Market Pulse Brief API", version="0.1.0")


@app.on_event("startup")
async def _startup() -> None:
    await db.connect()


@app.on_event("shutdown")
async def _shutdown() -> None:
    await db.close()


@app.get("/healthz")
async def healthz() -> dict[str, str]:
    return {"status": "ok"}


@app.get("/latest-brief", response_model=Brief)
async def latest_brief() -> Brief:
    sql = """
    SELECT brief_date, generated_at, verdict, brief_text
    FROM daily_market_briefs
    ORDER BY brief_date DESC
    LIMIT 1
    """
    async with db.pool.acquire() as conn:
        row = await conn.fetchrow(sql)
    if row is None:
        raise HTTPException(status_code=404, detail="No briefs available")
    return Brief(
        date=row["brief_date"],
        generated_at=row["generated_at"],
        verdict=row["verdict"],
        brief_text=row["brief_text"],
    )


@app.get("/brief/{date}", response_model=Brief)
async def brief_by_date(
    date: str = Path(..., description="YYYY-MM-DD"),
) -> Brief:
    sql = """
    SELECT brief_date, generated_at, verdict, brief_text
    FROM daily_market_briefs
    WHERE brief_date = $1::date
    LIMIT 1
    """
    async with db.pool.acquire() as conn:
        row = await conn.fetchrow(sql, date)
    if row is None:
        raise HTTPException(status_code=404, detail="Brief not found")
    return Brief(
        date=row["brief_date"],
        generated_at=row["generated_at"],
        verdict=row["verdict"],
        brief_text=row["brief_text"],
    )


@app.get("/brief-history", response_model=list[Brief])
async def brief_history(
    limit: int = Query(default=30, ge=1, le=365),
) -> list[Brief]:
    sql = """
    SELECT brief_date, generated_at, verdict, brief_text
    FROM daily_market_briefs
    ORDER BY brief_date DESC
    LIMIT $1
    """
    async with db.pool.acquire() as conn:
        rows = await conn.fetch(sql, limit)
    return [
        Brief(
            date=row["brief_date"],
            generated_at=row["generated_at"],
            verdict=row["verdict"],
            brief_text=row["brief_text"],
        )
        for row in rows
    ]


def _require_ingest_key(x_api_key: str | None) -> None:
    if not settings.ingest_api_key:
        raise HTTPException(
            status_code=500,
            detail="Server not configured: set INGEST_API_KEY",
        )
    if not x_api_key or x_api_key != settings.ingest_api_key:
        raise HTTPException(status_code=401, detail="Unauthorized")


@app.post("/ingest-brief", response_model=Brief)
async def ingest_brief(
    payload: IngestBrief,
    x_api_key: str | None = Header(default=None),
) -> Brief:
    _require_ingest_key(x_api_key)
    generated_at = payload.generated_at or datetime.now(timezone.utc)

    sql = """
    INSERT INTO daily_market_briefs (brief_date, generated_at, verdict, brief_text)
    VALUES ($1, $2, $3, $4)
    ON CONFLICT (brief_date)
    DO UPDATE SET
      generated_at = EXCLUDED.generated_at,
      verdict = EXCLUDED.verdict,
      brief_text = EXCLUDED.brief_text
    RETURNING brief_date, generated_at, verdict, brief_text
    """
    async with db.pool.acquire() as conn:
        row = await conn.fetchrow(
            sql,
            payload.date,
            generated_at,
            payload.verdict,
            payload.brief_text,
        )

    if row is None:
        raise HTTPException(status_code=500, detail="Failed to upsert brief")

    # Topic push is the simplest path for MVP (app subscribes to FCM topic).
    push.send_topic(
        title="Morning Market Brief",
        body=payload.verdict,
        data={"date": str(payload.date)},
    )

    return Brief(
        date=row["brief_date"],
        generated_at=row["generated_at"],
        verdict=row["verdict"],
        brief_text=row["brief_text"],
    )


@app.post("/devices/register")
async def register_device(
    payload: DeviceRegistration,
) -> dict[str, str]:
    sql = """
    INSERT INTO device_tokens (fcm_token, platform, last_seen_at)
    VALUES ($1, $2, NOW())
    ON CONFLICT (fcm_token)
    DO UPDATE SET
      platform = EXCLUDED.platform,
      last_seen_at = NOW()
    """
    async with db.pool.acquire() as conn:
        await conn.execute(sql, payload.fcm_token, payload.platform)
    return {"status": "ok"}


@app.post("/devices/unregister")
async def unregister_device(payload: DeviceRegistration) -> dict[str, str]:
    sql = "DELETE FROM device_tokens WHERE fcm_token = $1"
    async with db.pool.acquire() as conn:
        await conn.execute(sql, payload.fcm_token)
    return {"status": "ok"}
