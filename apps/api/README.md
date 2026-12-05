# AdGenius AI API

FastAPI service for authenticated workspace and film-project operations.

## Local setup

Requires Python 3.11+ and PostgreSQL 15+ with the core migration applied.

```bash
cd apps/api
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
uvicorn app.main:app --reload --port 8000
```

Set `DATABASE_URL`, `AUTH_JWKS_URL`, and `AUTH_ISSUER` to values from your configured authentication/database project. The API validates signed JWTs against the configured JWKS endpoint; it does not accept unsigned tokens or trust user IDs supplied in request bodies.

## Endpoints

- `GET /health` — database connectivity check.
- `GET /v1/me` — resolve the authenticated account.
- `GET/POST /v1/workspaces` — list or create workspaces.
- `GET/POST /v1/projects` — list or create projects for a workspace the user belongs to.
- `GET /v1/generation/status` — explicitly reports generation unavailable.

## Security notes

- Every business endpoint except health and generation status requires a signed bearer token.
- Project reads and writes check workspace membership server-side.
- Database credentials are server-only.
- Configure exact CORS origins; do not use wildcard origins with credentials.
- Apply database grants and tenant-isolation/RLS policies before production.
- The API currently has no signup UI, password handling, billing, media upload, or generation worker.
- The Supabase-compatible JWKS settings are an auth integration option, not evidence that a Supabase project is configured.

Never connect an external generative AI provider or pretrained generative model as a fallback.
