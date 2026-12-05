# AdGenius AI

**A multilingual, video-first AI filmmaking platform powered by proprietary models.**

AdGenius AI is designed to help creators produce short films, episodes, and feature-length movies (long-term target: up to three hours) through a unified film-production workspace.

## Product commitments

- Support both short-form productions and full-length films.
- Design multilingual support into the platform from the beginning.
- Prioritize the original AdGenius video model as the first model R&D program.
- Train all generative model weights from random initialization.
- Do not use pretrained open-weight generative models, hosted generative AI APIs, or external generative AI fallbacks.
- Never represent mock output as a real model generation.
- Treat three-hour film production as a long-term, scene-based orchestration and rendering capability.

## Current development status

The repository now contains the first web Film Studio frontend and a FastAPI backend foundation. The dashboard supports creating and searching temporary project drafts; the API contains authenticated workspace and project endpoints. Neither authentication nor PostgreSQL is configured for a live deployment yet. The frontend does not yet persist projects through the API.

**Video generation is not available.** The original AdGenius video model has not been trained or validated. No generated media is simulated or presented as real output.

## Architecture

- Web: Next.js, React, TypeScript
- API: Python, FastAPI, SQLAlchemy
- Model research: PyTorch, with all learned model weights initialized randomly
- Database: PostgreSQL
- Jobs: Redis-backed queue and independent workers (planned)
- Media: S3-compatible object storage (planned)
- Rendering: dedicated renderer/worker service (planned)
- Web hosting: Vercel for the web application; GPU training and inference run separately

## Run the web application

Requirements: Node.js 20+.

```bash
npm install
npm run dev
```

Open http://localhost:3000.

## Run the API

Requirements: Python 3.11+ and PostgreSQL 15+ with `database/migrations/0001_film_studio_core.sql` applied.

```bash
cd apps/api
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
uvicorn app.main:app --reload --port 8000
```

Configure the server-side database URL and trusted JWT JWKS/issuer values in `apps/api/.env`. The API currently supports a Supabase Auth-compatible JWT/JWKS configuration; this does not mean an auth or database project has already been connected.

See:
- Web setup: docs/WEB-APP-SETUP.md
- API setup and security: apps/api/README.md
- Coding-agent implementation brief: docs/CODING-AGENT-PROMPT.md

## Database and model foundations

- Core schema: database/migrations/0001_film_studio_core.sql
- Architecture: docs/ARCHITECTURE.md
- Database design: docs/DATABASE.md
- Video model specification: docs/VIDEO-MODEL.md
- Development roadmap: docs/ROADMAP.md
- Security and data governance: docs/SECURITY.md

## Important production gaps

Before a public launch, the project still needs configured authentication and PostgreSQL credentials, production tenant isolation/RLS and database grants, frontend-to-API integration, persistent project/script/scene/shot editing, automated tests, deployment configuration, private media storage, billing/credits, and operational monitoring.

The API enforces workspace membership for project operations. Production database permissions and tenant-isolation policies must still be reviewed and applied before launch.

## Non-goals for the first release

- One-shot generation of a complete feature film.
- Claims of production-quality video generation before evaluation.
- Hidden use of third-party generative models or APIs.
- Fake demo generations presented as real outputs.

## License

All rights reserved unless a separate license is added by the repository owner.
