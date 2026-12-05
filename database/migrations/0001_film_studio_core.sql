-- AdGenius AI: initial film-studio core schema
-- PostgreSQL 15+. This migration creates application-owned tables only.
-- Authentication provider integration and row-level security policies are intentionally separate.

CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TYPE project_format AS ENUM ('short_film', 'feature_film', 'series_episode');
CREATE TYPE project_status AS ENUM ('draft', 'planning', 'in_production', 'rendering', 'completed', 'archived');
CREATE TYPE scene_status AS ENUM ('draft', 'ready', 'in_production', 'completed');
CREATE TYPE generation_status AS ENUM ('queued', 'running', 'succeeded', 'failed', 'cancelled');
CREATE TYPE asset_kind AS ENUM ('image', 'video', 'audio', 'document', 'subtitle', 'other');
CREATE TYPE credit_transaction_kind AS ENUM ('grant', 'purchase', 'reserve', 'commit', 'release', 'refund', 'adjustment');

CREATE TABLE app_users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  auth_subject TEXT UNIQUE,
  email TEXT UNIQUE,
  display_name TEXT,
  preferred_language TEXT NOT NULL DEFAULT 'en',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE workspaces (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  owner_user_id UUID NOT NULL REFERENCES app_users(id) ON DELETE RESTRICT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE workspace_members (
  workspace_id UUID NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES app_users(id) ON DELETE CASCADE,
  role TEXT NOT NULL CHECK (role IN ('owner', 'admin', 'editor', 'viewer')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (workspace_id, user_id)
);

CREATE TABLE film_projects (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  workspace_id UUID NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
  created_by UUID NOT NULL REFERENCES app_users(id) ON DELETE RESTRICT,
  title TEXT NOT NULL,
  logline TEXT,
  format project_format NOT NULL DEFAULT 'short_film',
  target_duration_seconds INTEGER CHECK (target_duration_seconds IS NULL OR target_duration_seconds > 0),
  primary_language TEXT NOT NULL DEFAULT 'en',
  status project_status NOT NULL DEFAULT 'draft',
  aspect_ratio TEXT NOT NULL DEFAULT '16:9',
  metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX film_projects_workspace_created_idx ON film_projects(workspace_id, created_at DESC);

CREATE TABLE project_languages (
  project_id UUID NOT NULL REFERENCES film_projects(id) ON DELETE CASCADE,
  language_code TEXT NOT NULL,
  purpose TEXT NOT NULL DEFAULT 'dialogue' CHECK (purpose IN ('dialogue', 'subtitles', 'interface', 'voiceover')),
  PRIMARY KEY (project_id, language_code, purpose)
);

CREATE TABLE scripts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id UUID NOT NULL REFERENCES film_projects(id) ON DELETE CASCADE,
  version INTEGER NOT NULL CHECK (version > 0),
  language_code TEXT NOT NULL DEFAULT 'en',
  content TEXT NOT NULL DEFAULT '',
  created_by UUID NOT NULL REFERENCES app_users(id) ON DELETE RESTRICT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(project_id, version, language_code)
);

CREATE TABLE characters (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id UUID NOT NULL REFERENCES film_projects(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  description TEXT,
  visual_reference_asset_id UUID,
  voice_profile JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX characters_project_idx ON characters(project_id);

CREATE TABLE scenes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id UUID NOT NULL REFERENCES film_projects(id) ON DELETE CASCADE,
  script_id UUID REFERENCES scripts(id) ON DELETE SET NULL,
  scene_number INTEGER NOT NULL CHECK (scene_number > 0),
  title TEXT NOT NULL,
  description TEXT,
  location_name TEXT,
  time_of_day TEXT,
  language_code TEXT NOT NULL DEFAULT 'en',
  estimated_duration_seconds INTEGER CHECK (estimated_duration_seconds IS NULL OR estimated_duration_seconds > 0),
  status scene_status NOT NULL DEFAULT 'draft',
  continuity_notes JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(project_id, scene_number)
);
CREATE INDEX scenes_project_order_idx ON scenes(project_id, scene_number);

CREATE TABLE shots (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  scene_id UUID NOT NULL REFERENCES scenes(id) ON DELETE CASCADE,
  shot_number INTEGER NOT NULL CHECK (shot_number > 0),
  prompt TEXT NOT NULL,
  camera_direction TEXT,
  motion_direction TEXT,
  duration_seconds NUMERIC(6,2) NOT NULL DEFAULT 5 CHECK (duration_seconds > 0 AND duration_seconds <= 60),
  aspect_ratio TEXT NOT NULL DEFAULT '16:9',
  character_ids UUID[] NOT NULL DEFAULT '{}',
  continuity_reference JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(scene_id, shot_number)
);

CREATE TABLE media_assets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  workspace_id UUID NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
  project_id UUID REFERENCES film_projects(id) ON DELETE CASCADE,
  scene_id UUID REFERENCES scenes(id) ON DELETE SET NULL,
  shot_id UUID REFERENCES shots(id) ON DELETE SET NULL,
  created_by UUID REFERENCES app_users(id) ON DELETE SET NULL,
  kind asset_kind NOT NULL,
  storage_provider TEXT NOT NULL,
  storage_key TEXT NOT NULL,
  mime_type TEXT,
  size_bytes BIGINT CHECK (size_bytes IS NULL OR size_bytes >= 0),
  checksum_sha256 TEXT,
  provenance JSONB NOT NULL DEFAULT '{}'::jsonb,
  is_generated BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(storage_provider, storage_key)
);
ALTER TABLE characters
  ADD CONSTRAINT characters_visual_reference_asset_fk
  FOREIGN KEY (visual_reference_asset_id) REFERENCES media_assets(id) ON DELETE SET NULL;

CREATE TABLE model_registry (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  model_name TEXT NOT NULL,
  model_family TEXT NOT NULL,
  version TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('research', 'training', 'evaluation', 'validated', 'retired')),
  initialization_method TEXT NOT NULL DEFAULT 'random',
  pretrained_weights_used BOOLEAN NOT NULL DEFAULT false CHECK (pretrained_weights_used = false),
  artifact_storage_key TEXT,
  config JSONB NOT NULL DEFAULT '{}'::jsonb,
  evaluation_summary JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(model_name, version)
);

CREATE TABLE generation_jobs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  workspace_id UUID NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
  project_id UUID NOT NULL REFERENCES film_projects(id) ON DELETE CASCADE,
  scene_id UUID REFERENCES scenes(id) ON DELETE SET NULL,
  shot_id UUID REFERENCES shots(id) ON DELETE SET NULL,
  requested_by UUID NOT NULL REFERENCES app_users(id) ON DELETE RESTRICT,
  model_id UUID REFERENCES model_registry(id) ON DELETE SET NULL,
  task_type TEXT NOT NULL CHECK (task_type IN ('video', 'image', 'speech', 'music', 'sound', 'render')),
  status generation_status NOT NULL DEFAULT 'queued',
  prompt TEXT,
  input JSONB NOT NULL DEFAULT '{}'::jsonb,
  output JSONB NOT NULL DEFAULT '{}'::jsonb,
  error_code TEXT,
  error_message TEXT,
  credits_reserved INTEGER NOT NULL DEFAULT 0 CHECK (credits_reserved >= 0),
  credits_committed INTEGER NOT NULL DEFAULT 0 CHECK (credits_committed >= 0),
  idempotency_key TEXT NOT NULL,
  started_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(workspace_id, idempotency_key)
);
CREATE INDEX generation_jobs_queue_idx ON generation_jobs(status, created_at) WHERE status IN ('queued', 'running');

CREATE TABLE credit_wallets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  workspace_id UUID NOT NULL UNIQUE REFERENCES workspaces(id) ON DELETE CASCADE,
  balance INTEGER NOT NULL DEFAULT 0 CHECK (balance >= 0),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE credit_transactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  wallet_id UUID NOT NULL REFERENCES credit_wallets(id) ON DELETE RESTRICT,
  generation_job_id UUID REFERENCES generation_jobs(id) ON DELETE SET NULL,
  kind credit_transaction_kind NOT NULL,
  amount INTEGER NOT NULL CHECK (amount > 0),
  idempotency_key TEXT NOT NULL UNIQUE,
  description TEXT,
  created_by UUID REFERENCES app_users(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX credit_transactions_wallet_created_idx ON credit_transactions(wallet_id, created_at DESC);

CREATE TABLE voice_consents (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES app_users(id) ON DELETE CASCADE,
  workspace_id UUID NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
  voice_owner_name TEXT NOT NULL,
  consent_method TEXT NOT NULL,
  consent_asset_id UUID REFERENCES media_assets(id) ON DELETE SET NULL,
  permitted_uses TEXT[] NOT NULL,
  expires_at TIMESTAMPTZ,
  revoked_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX voice_consents_active_idx ON voice_consents(user_id, workspace_id) WHERE revoked_at IS NULL;

CREATE TABLE audit_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  workspace_id UUID REFERENCES workspaces(id) ON DELETE CASCADE,
  actor_user_id UUID REFERENCES app_users(id) ON DELETE SET NULL,
  action TEXT NOT NULL,
  resource_type TEXT NOT NULL,
  resource_id UUID,
  details JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX audit_logs_workspace_created_idx ON audit_logs(workspace_id, created_at DESC);

-- NOTE: production deployments must add tenant-isolation/RLS policies and use
-- transactional reserve/commit/release functions before exposing credit mutations.
