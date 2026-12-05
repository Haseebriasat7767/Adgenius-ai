# Database Design

PostgreSQL is the source of truth for users, workspaces, films, production structure, jobs, assets, model metadata, and billing. Media bytes live in private object storage; the database stores object keys and metadata.

## Core entities
| Table | Purpose |
|---|---|
| users | Application user profile linked to auth identity |
| workspaces | Personal or team studio |
| workspace_members | Workspace membership and roles |
| film_projects | Film/episode/short project and production settings |
| project_languages | Languages used in a project |
| scripts | Versioned screenplay/script documents |
| acts | Story sections and ordering |
| scenes | Scene-level story and production metadata |
| shots | Shot-level prompts, camera, duration and ordering |
| characters | Canonical character identity |
| character_versions | Versioned appearance, wardrobe and reference metadata |
| character_voices | Voice assignment metadata |
| locations | Reusable scene environments |
| dialogue_lines | Speaker, text, language, timing and delivery |
| generation_jobs | Queued work and lifecycle state |
| generation_assets | Generated or uploaded media metadata |
| model_registry | Model family, version, checkpoint and capability metadata |
| training_runs | Training configuration, code revision and outcome |
| datasets | Dataset source, license, consent and provenance |
| dataset_items | Per-item provenance and processing status |
| render_jobs | Scene/act/film assembly tasks |
| film_exports | Completed export metadata |
| credit_wallets | Cached wallet balance; ledger remains authoritative |
| credit_transactions | Immutable credit ledger |
| credit_reservations | Holds associated with jobs |
| subscriptions | Plan and billing state |
| voice_consents | Authorization, scope, verification and revocation |
| audit_logs | Security and administrative events |

## Relationship and integrity rules
1. Every project belongs to a workspace.
2. Acts, scenes, shots, characters, dialogue, and exports are scoped to a project.
3. Scene and shot ordering uses explicit integer positions with uniqueness constraints within the parent.
4. Every generation job records its requested model family and exact model version, if assigned.
5. Every generated asset records its originating job and storage object key.
6. Model releases reference training runs and dataset manifests.
7. Every dataset records rights status, source, license, permitted use, and review state.
8. Every voice profile references a consent record. Revocation blocks future use.
9. Credit ledger rows are append-only; corrections use compensating transactions.
10. Long-running jobs use explicit states, timestamps, retry counts, and idempotency keys.
11. Soft deletion may be used for project organization, but legal deletion workflows must remove or cryptographically invalidate associated private media where required.

## Recommended generation job states
queued, reserved, running, validating, succeeded, failed, cancel_requested, cancelled, retry_wait.

State changes must be validated server-side. Terminal states are succeeded, failed, and cancelled.

## Credit lifecycle
- Create job and reserve estimated credits in one database transaction.
- Execute work outside the transaction.
- On success, commit actual credits and release any unused reservation.
- On permanent failure or eligible cancellation, release reservation.
- Use unique idempotency keys to prevent duplicate charges.
- Reconcile wallet balance from the ledger periodically.

## Initial migration strategy
Create tables in dependency order, use UUID primary keys, timestamptz timestamps, foreign keys, check constraints, and indexes for workspace/project/job lookup. Add Row Level Security policies before exposing tables to a browser client. Never expose service-role credentials to the frontend.

The first SQL migration is a foundation, not the complete production schema. Expand it through reviewed, numbered migrations.
