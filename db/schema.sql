-- Market Pulse (MVP) - minimal storage for generated briefs

CREATE TABLE IF NOT EXISTS daily_market_briefs (
  id BIGSERIAL PRIMARY KEY,
  brief_date DATE NOT NULL UNIQUE,
  generated_at TIMESTAMPTZ NOT NULL,
  verdict TEXT NOT NULL,
  brief_text TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_daily_market_briefs_generated_at
  ON daily_market_briefs (generated_at DESC);

-- Optional: if you do per-device pushes (instead of FCM topics), store device tokens here.
CREATE TABLE IF NOT EXISTS device_tokens (
  id BIGSERIAL PRIMARY KEY,
  fcm_token TEXT NOT NULL UNIQUE,
  platform TEXT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  last_seen_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_device_tokens_last_seen_at
  ON device_tokens (last_seen_at DESC);
