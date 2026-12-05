# AdGenius AI — Technical Architecture

## 1. Product scope
AdGenius AI supports short films, episodes, and feature films. The long-term feature-film target is up to three hours. Productions are decomposed into projects, acts, scenes, shots, media assets, audio tracks, and render jobs. The system must be resumable: a failed shot or render should not require restarting an entire film.

The platform is multilingual by design. Language is explicit metadata on scripts, dialogue lines, prompts, voice profiles, subtitles, and exports. Initial target languages include English, Urdu, Arabic, Punjabi, Pashto, Hindi, Spanish, French, German, and Chinese; availability must be reported per capability and model version rather than assumed.

## 2. Non-negotiable model policy
All generative model weights developed by AdGenius AI start from random initialization. Do not integrate pretrained generative checkpoints, external hosted generative APIs, or fallback providers. Standard software libraries and non-generative infrastructure are allowed. Any learned tokenizer, text encoder, visual encoder, speech model, or other learned component must follow the same from-scratch rule if it is part of the proprietary model stack.

Dataset licenses, rights, consent, provenance, and permitted uses must be recorded before data enters training. Model cards and training-run records must identify datasets and code versions.

## 3. System components
### Web application
Next.js + TypeScript + Tailwind CSS. Responsibilities: authentication UX, workspaces, film project management, script/scene/shot planning, asset library, timeline/editor, job progress, credits, subscriptions, and exports.

### Platform API
Python + FastAPI. Responsibilities: authorization, workspace and project APIs, validation, job creation, credit reservation, model registry access, asset metadata, render orchestration, and audit events.

### Workers and queues
Redis-backed queues dispatch independent, idempotent jobs. Worker classes include video training, video inference, asset processing, audio processing, and film rendering. Training/inference workers run on GPU infrastructure, not Vercel serverless functions.

### Storage
PostgreSQL stores transactional metadata. S3-compatible object storage stores source uploads, generated media, audio, previews, checkpoints, and exports. Use private buckets by default and signed, short-lived access URLs.

### Model registry
Track model family, version, architecture configuration, random initialization provenance, checkpoint hashes, training run, dataset manifest, evaluation results, supported tasks, supported languages, and release status.

### Renderer
A dedicated service assembles shots and tracks into scenes, acts, and films. It handles frame rate, resolution, aspect ratio, audio synchronization, subtitles, transitions, and export profiles. Rendering is a queued, resumable operation.

## 4. Video-first model family
The first R&D target is the AdGenius Video Foundation Model. Its research design may include:
- multilingual prompt tokenization and conditioning developed without pretrained weights;
- visual/video representation learning from rights-cleared data;
- temporal generation network;
- spatial and temporal decoding;
- conditioning for motion, camera, duration, and scene constraints;
- temporal consistency and evaluation.

The initial scope should be short clips. Longer scenes and feature films are built by planning and joining many shots, not by requiring one enormous inference call.

## 5. Reliability and credits
Generation jobs follow reserve → execute → commit or release. Credit ledger entries are immutable. A retry uses an idempotency key. A failed, cancelled-before-execution, or permanently invalid job releases its reservation according to policy. Do not deduct twice on retries.

## 6. Deployment boundaries
Vercel hosts the web app and suitable lightweight API routes only. FastAPI, Redis workers, renderer, object storage, and GPU workloads are deployed independently. Secrets remain server-side. No GPU credentials or private voice samples belong in Git.

## 7. Capability honesty
Every model version declares task and language support with evaluation status. UI controls for unavailable capabilities are disabled or labelled research preview. A generation is successful only when an actual asset exists, passes validation, and is linked to the job.
