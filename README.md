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

The repository contains a Next.js Film Studio frontend and a FastAPI backend foundation. A dedicated Supabase PostgreSQL project has been created in the Mumbai region on the Free plan. The core schema, tenant-isolation RLS policies, Auth-user profile trigger, and indexes have been applied. The frontend now includes Supabase email/password signup and login, first-workspace onboarding, and database-backed workspace/project creation. The FastAPI service is not yet deployed; the first frontend milestone uses Supabase's publishable client key and RLS-protected Data API directly.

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

Copy `apps/web/.env.example` to `apps/web/.env.local` (or configure the same variables in your hosting provider), then open http://localhost:3000. The publishable key is designed for browser use; never put a database password, service-role key, or secret key in a `NEXT_PUBLIC_` variable.

## Run the API

Requirements: Python 3.11+ and PostgreSQL 15+ with migrations `0001_film_studio_core.sql` through `0008_qualify_tenant_rls_columns.sql` applied.

```bash
cd apps/api
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
uvicorn app.main:app --reload --port 8000
```

Configure the server-side database URL and trusted JWT JWKS/issuer values in `apps/api/.env`. AdGenius AI's Supabase Auth issuer/JWKS endpoints are prefilled in `.env.example`; the database password must be obtained from the project owner dashboard and stored only in the API host's secret environment.

See:
- Web setup: docs/WEB-APP-SETUP.md
- API setup and security: apps/api/README.md
- Coding-agent implementation brief: docs/CODING-AGENT-PROMPT.md

## Database and model foundations

- Core schema: database/migrations/0001_film_studio_core.sql
- Tenant isolation and RLS: database/migrations/0002_tenant_rls_security.sql
- Foreign-key indexes: database/migrations/0003_index_foreign_keys.sql
- Auth user profile trigger: database/migrations/0004_auth_user_profile_provisioning.sql
- Workspace owner index: database/migrations/0005_index_workspace_owner.sql
- Workspace membership RLS correction: database/migrations/0006_workspace_members_rls_fix.sql
- Initial workspace wallet policy: database/migrations/0007_workspace_wallet_insert.sql
- Fully qualified tenant RLS predicates: database/migrations/0008_qualify_tenant_rls_columns.sql
- Architecture: docs/ARCHITECTURE.md
- Database design: docs/DATABASE.md
- Video model specification: docs/VIDEO-MODEL.md
- Development roadmap: docs/ROADMAP.md
- Security and data governance: docs/SECURITY.md

## Important production gaps

Before a public launch, the project still needs end-to-end authenticated-user tests, API hosting and server-side database credentials, password-reset and production email-delivery configuration, persistent script/character/scene/shot editors, private media storage, transactional credit reserve/commit/release functions, billing, and operational monitoring.

The browser app uses the Supabase publishable key only; row access is controlled by RLS. RLS is enabled on all 16 application tables. Supabase security advisor returned no findings; performance advisor's remaining INFO-level finding is an unused-index report on a new, low-traffic schema, while the missing workspace-owner index was added. End-to-end authenticated-user policy tests are still pending.

## Non-goals for the first release

- One-shot generation of a complete feature film.
- Claims of production-quality video generation before evaluation.
- Hidden use of third-party generative models or APIs.
- Fake demo generations presented as real outputs.

## License

All rights reserved unless a separate license is added by the repository owner.
