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
This repository is at the foundation/specification stage. The existence of model folders, interfaces, schemas, or training code does not mean a model has been trained or that generation is available. Video generation must remain clearly marked unavailable/research until an original model produces validated assets.

## Planned architecture
- Web: Next.js, TypeScript, Tailwind CSS
- API: Python, FastAPI
- Model research: PyTorch, with all learned model weights initialized randomly
- Database: PostgreSQL
- Jobs: Redis-backed queue and independent workers
- Media: S3-compatible object storage
- Rendering: dedicated renderer/worker service
- Web hosting: Vercel for the web application; GPU training and inference run separately

## First implementation milestones
1. Establish the SaaS and film-project foundation.
2. Define versioned film, act, scene, shot, character, asset, and job schemas.
3. Specify the original video model and evaluation protocol.
4. Build licensed-data ingestion and provenance tracking.
5. Implement small-scale research experiments and benchmark them.
6. Connect actual inference only after the model produces validated outputs.

## Documentation
- Architecture: docs/ARCHITECTURE.md
- Database design: docs/DATABASE.md
- Video model specification: docs/VIDEO-MODEL.md
- Development roadmap: docs/ROADMAP.md
- Security and data governance: docs/SECURITY.md

## Non-goals for the first release
- One-shot generation of a complete feature film.
- Claims of production-quality video generation before evaluation.
- Hidden use of third-party generative models or APIs.
- Fake demo generations presented as real outputs.

## License
All rights reserved unless a separate license is added by the repository owner.
