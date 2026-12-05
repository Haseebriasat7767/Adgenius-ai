from typing import Any
from uuid import UUID

from fastapi import Depends, FastAPI, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from sqlalchemy import text
from sqlalchemy.exc import SQLAlchemyError
from sqlalchemy.orm import Session

from app.config import get_settings
from app.database import get_db
from app.security import current_user

settings = get_settings()
app = FastAPI(
    title="AdGenius AI API",
    version="0.1.0",
    description="Workspace and film-project API. Generative media endpoints are intentionally unavailable.",
)
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.allowed_origins,
    allow_credentials=True,
    allow_methods=["GET", "POST", "PATCH", "DELETE", "OPTIONS"],
    allow_headers=["Authorization", "Content-Type"],
)


@app.middleware("http")
async def apply_security_headers(request, call_next):
    response = await call_next(request)
    response.headers["X-Content-Type-Options"] = "nosniff"
    response.headers["X-Frame-Options"] = "DENY"
    response.headers["Referrer-Policy"] = "no-referrer"
    response.headers["Permissions-Policy"] = "camera=(), microphone=(), geolocation=()"
    if request.url.path.startswith("/v1/"):
        response.headers["Cache-Control"] = "no-store"
    if settings.app_env.lower() == "production":
        response.headers["Strict-Transport-Security"] = "max-age=31536000; includeSubDomains"
    return response


class WorkspaceCreate(BaseModel):
    name: str = Field(min_length=2, max_length=100)


class ProjectCreate(BaseModel):
    workspace_id: UUID
    title: str = Field(min_length=1, max_length=160)
    logline: str | None = Field(default=None, max_length=2000)
    format: str = Field(default="short_film", pattern="^(short_film|feature_film|series_episode)$")
    target_duration_seconds: int | None = Field(default=None, ge=1, le=10800)
    primary_language: str = Field(default="ur", min_length=2, max_length=12)
    aspect_ratio: str = Field(default="16:9", pattern="^(16:9|9:16|1:1|4:3|2.39:1)$")


def ensure_user(db: Session, claims: dict[str, Any]) -> UUID:
    subject = str(claims["sub"])
    email = claims.get("email")
    row = db.execute(
        text("""
            INSERT INTO app_users (auth_subject, email, display_name)
            VALUES (:subject, :email, :display_name)
            ON CONFLICT (auth_subject) DO UPDATE
              SET email = COALESCE(EXCLUDED.email, app_users.email),
                  updated_at = now()
            RETURNING id
        """),
        {"subject": subject, "email": email, "display_name": claims.get("user_metadata", {}).get("full_name")},
    ).scalar_one()
    return row


def require_membership(db: Session, workspace_id: UUID, user_id: UUID) -> None:
    allowed = db.execute(
        text("SELECT 1 FROM workspace_members WHERE workspace_id = :workspace_id AND user_id = :user_id"),
        {"workspace_id": workspace_id, "user_id": user_id},
    ).first()
    if not allowed:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Workspace not found")


@app.get("/health")
def health(db: Session = Depends(get_db)) -> dict[str, str]:
    try:
        db.execute(text("SELECT 1"))
    except SQLAlchemyError as exc:
        raise HTTPException(status_code=503, detail="Database unavailable") from exc
    return {"status": "ok", "database": "connected", "service": "adgenius-api"}


@app.get("/v1/me")
def me(
    claims: dict[str, Any] = Depends(current_user),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    user_id = ensure_user(db, claims)
    db.commit()
    return {"id": str(user_id), "email": claims.get("email"), "auth_subject": claims["sub"]}


@app.get("/v1/workspaces")
def list_workspaces(
    claims: dict[str, Any] = Depends(current_user),
    db: Session = Depends(get_db),
) -> list[dict[str, Any]]:
    user_id = ensure_user(db, claims)
    rows = db.execute(
        text("""
            SELECT w.id, w.name, wm.role, w.created_at
            FROM workspaces w
            JOIN workspace_members wm ON wm.workspace_id = w.id
            WHERE wm.user_id = :user_id
            ORDER BY w.created_at DESC
        """),
        {"user_id": user_id},
    ).mappings().all()
    db.commit()
    return [dict(row) for row in rows]


@app.post("/v1/workspaces", status_code=status.HTTP_201_CREATED)
def create_workspace(
    payload: WorkspaceCreate,
    claims: dict[str, Any] = Depends(current_user),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    try:
        user_id = ensure_user(db, claims)
        workspace_id = db.execute(
            text("INSERT INTO workspaces (name, owner_user_id) VALUES (:name, :user_id) RETURNING id"),
            {"name": payload.name.strip(), "user_id": user_id},
        ).scalar_one()
        db.execute(
            text("INSERT INTO workspace_members (workspace_id, user_id, role) VALUES (:workspace_id, :user_id, 'owner')"),
            {"workspace_id": workspace_id, "user_id": user_id},
        )
        db.execute(
            text("INSERT INTO credit_wallets (workspace_id, balance) VALUES (:workspace_id, 0)"),
            {"workspace_id": workspace_id},
        )
        db.commit()
        return {"id": str(workspace_id), "name": payload.name.strip(), "role": "owner"}
    except Exception:
        db.rollback()
        raise


@app.get("/v1/projects")
def list_projects(
    workspace_id: UUID,
    claims: dict[str, Any] = Depends(current_user),
    db: Session = Depends(get_db),
) -> list[dict[str, Any]]:
    user_id = ensure_user(db, claims)
    require_membership(db, workspace_id, user_id)
    rows = db.execute(
        text("""
            SELECT id, title, logline, format, target_duration_seconds,
                   primary_language, status, aspect_ratio, created_at, updated_at
            FROM film_projects
            WHERE workspace_id = :workspace_id
            ORDER BY created_at DESC
        """),
        {"workspace_id": workspace_id},
    ).mappings().all()
    db.commit()
    return [dict(row) for row in rows]


@app.post("/v1/projects", status_code=status.HTTP_201_CREATED)
def create_project(
    payload: ProjectCreate,
    claims: dict[str, Any] = Depends(current_user),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    try:
        user_id = ensure_user(db, claims)
        require_membership(db, payload.workspace_id, user_id)
        row = db.execute(
            text("""
                INSERT INTO film_projects (
                    workspace_id, created_by, title, logline, format,
                    target_duration_seconds, primary_language, aspect_ratio
                ) VALUES (
                    :workspace_id, :created_by, :title, :logline, :format,
                    :duration, :language, :aspect_ratio
                )
                RETURNING id, title, logline, format, target_duration_seconds,
                          primary_language, status, aspect_ratio, created_at, updated_at
            """),
            {
                "workspace_id": payload.workspace_id,
                "created_by": user_id,
                "title": payload.title.strip(),
                "logline": payload.logline,
                "format": payload.format,
                "duration": payload.target_duration_seconds,
                "language": payload.primary_language,
                "aspect_ratio": payload.aspect_ratio,
            },
        ).mappings().one()
        db.commit()
        return dict(row)
    except Exception:
        db.rollback()
        raise


@app.get("/v1/generation/status")
def generation_status() -> dict[str, str]:
    return {
        "status": "unavailable",
        "reason": "The original AdGenius generative models are not trained or validated yet.",
    }
