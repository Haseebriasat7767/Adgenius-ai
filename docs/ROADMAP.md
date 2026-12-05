# Development Roadmap

## Phase 0 — Repository and engineering foundation
- [x] Create initial product and architecture documentation.
- [ ] Add monorepo workspace configuration and coding standards.
- [ ] Add CI checks, formatting, linting, type checking, and tests.
- [ ] Add environment variable examples with no secrets.
- [ ] Add Docker development services for PostgreSQL and Redis.

## Phase 1 — SaaS and Film Studio foundation
- [ ] Next.js app shell and responsive studio navigation.
- [ ] Authentication and workspace membership.
- [ ] Create short-film, episode, and feature-film projects.
- [ ] Script, act, scene, shot, character, location, and dialogue CRUD.
- [ ] Project language registry and per-project language selection.
- [ ] Private media upload and asset library.
- [ ] Job status API and queue abstraction.
- [ ] Credit wallet with immutable ledger and reservation lifecycle.
- [ ] No demo generations; unavailable model states are explicit.

## Phase 2 — Video model research infrastructure
- [ ] Dataset registry and provenance manifests.
- [ ] Rights and license review workflow.
- [ ] Video preprocessing and quality validation.
- [ ] Random initialization and configuration capture.
- [ ] Training loop, checkpointing, experiment tracking.
- [ ] Evaluation harness and held-out test split.
- [ ] GPU worker interface.

## Phase 3 — First original video model experiments
- [ ] Train small-scale model from random initialization.
- [ ] Verify reproducibility and checkpoint restoration.
- [ ] Evaluate short-clip generation.
- [ ] Measure temporal stability and prompt adherence.
- [ ] Publish internal model card and limitations.
- [ ] Integrate only validated checkpoints into internal inference.

## Phase 4 — Visual continuity
- [ ] Original image/visual generation research.
- [ ] Character identity and appearance versioning.
- [ ] Location, costume, and prop continuity.
- [ ] Shot-to-shot reference management.

## Phase 5 — Multilingual speech and voice
- [ ] Language-specific test corpus and coverage reporting.
- [ ] Original speech recognition and speech generation research.
- [ ] Consent and identity verification for voice adaptation.
- [ ] Voice revocation and deletion workflow.
- [ ] Dialogue timing and lip-sync research.

## Phase 6 — Music and sound
- [ ] Original music generation research.
- [ ] Sound-effect and ambience generation research.
- [ ] Audio tracks, mixing, loudness and synchronization.

## Phase 7 — Film production engine
- [ ] Script-to-shot planning and production orchestration.
- [ ] Resumable scene and shot generation.
- [ ] Timeline editor and audio/video assembly.
- [ ] Subtitles, transitions, color and export profiles.
- [ ] Long-form render queue and recovery.
- [ ] Quality checks across complete films.

## Phase 8 — Commercial release and scale
- [ ] Subscription and credit packages.
- [ ] Usage metering and cost controls.
- [ ] Team collaboration and permissions.
- [ ] GPU scheduling and capacity planning.
- [ ] Security review, abuse prevention and privacy review.
- [ ] Gradual language and format expansion.

## Release principle
A phase is complete only when its tests and acceptance criteria pass. A planned feature is not a delivered capability. A model is not production-ready merely because training code exists.
