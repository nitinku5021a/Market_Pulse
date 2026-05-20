# Market Pulse (MVP)

This repo currently contains:
- The extracted design doc (`docs/design.md`)
- A minimal Postgres schema (`db/schema.sql`)
- A minimal read-only backend API scaffold (`backend/app/main.py`)
- An OpenAPI spec (`docs/openapi.yaml`)

## Backend (Brief API)
### Prereqs
- Python 3.11+
- PostgreSQL

### 1) Create schema
Run `db/schema.sql` against your Postgres database (creates `daily_market_briefs`).

### 2) Install deps
From `backend/`:
```bash
pip install -r requirements.txt
```

### 3) Configure DB
Set `DATABASE_URL`, for example:
```bash
export DATABASE_URL='postgresql://postgres:postgres@localhost:5432/market_pulse'
```

### 3b) Configure ingest + push (for n8n → users)
Set an API key so only n8n (or your workflow) can call ingestion:
```bash
export INGEST_API_KEY='change-me'
```

Optional: enable FCM push (topic-based) by providing a Firebase Admin service account JSON file path:
```bash
export FIREBASE_SERVICE_ACCOUNT_JSON='/path/to/service-account.json'
export FCM_TOPIC='morning-briefs'
```

### 4) Run
From `backend/`:
```bash
uvicorn app.main:app --reload --port 8000
```

Endpoints:
- `GET /latest-brief`
- `GET /brief/{date}` (e.g. `/brief/2026-05-20`)
- `GET /brief-history?limit=30`
- `POST /ingest-brief` (requires `X-API-Key: $INGEST_API_KEY`)
- `POST /devices/register` (optional)
- `POST /devices/unregister` (optional)
- `GET /healthz`

## n8n integration (recommended MVP)
At ~8:00 AM IST, have n8n call `POST /ingest-brief` with the generated output:
- Store the brief in Postgres (upsert by `date`)
- Trigger an FCM push with the verdict line

Example request body:
```json
{
  "date": "2026-05-20",
  "generated_at": "2026-05-20T02:15:00Z",
  "brief_text": "Equities: ...\nVolatility: ...\n...",
  "verdict": "Risk-off global setup with elevated volatility; expect cautious Indian open."
}
```

## Mobile app (FCM delivery)
Simplest pattern is **topic push**:
- App subscribes to the `FCM_TOPIC` (default `morning-briefs`)
- Backend publishes notifications to that topic on ingest

## Mobile app (Flutter)
Scaffolded in `mobile/` with:
- Riverpod + Dio + Hive cache (last 30 briefs)
- Home / History / Brief detail screens
- FCM topic subscription + local notifications

Run (after Flutter + Firebase setup):
```bash
cd mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000 --dart-define=FCM_TOPIC=morning-briefs
```

Firebase notes:
- Add `google-services.json` (Android) / `GoogleService-Info.plist` (iOS) in the standard FlutterFire locations.
- This scaffold calls `Firebase.initializeApp()` without generated `firebase_options.dart` (works when native config files are present).
