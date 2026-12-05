# AdGenius Video Foundation Model — Research Specification

## Objective
Develop AdGenius's first proprietary video-generation model from random initialization. The initial research target is short, controllable clips. Feature-length films are a production-engine goal achieved by planning and assembling shots over time.

## Strict initialization policy
- Initialize all learned model weights randomly.
- Do not load pretrained checkpoints or pretrained learned encoders.
- Do not call hosted generative AI services.
- Do not use pretrained open-weight image, video, language, or audio models as hidden dependencies.
- Document initialization code, random seeds, architecture configuration, training code revision, and checkpoint hashes.
- Ordinary non-generative software libraries and infrastructure are permitted.

## Research subsystems
1. Text processing: tokenizer and multilingual conditioning components. Document vocabulary construction and language coverage.
2. Video data pipeline: ingest rights-cleared video, validate metadata, normalize frame rate/resolution, create clips, and store provenance manifests.
3. Visual representation: train visual feature representations from scratch.
4. Temporal model: learn motion and frame-to-frame dependencies.
5. Generation objective: evaluate suitable generative training objectives experimentally; record why an objective is selected.
6. Decoder: reconstruct frames at declared output sizes.
7. Conditioning: prompt, duration, aspect ratio, camera motion, action, and optional reference metadata.
8. Evaluation: prompt adherence, temporal stability, motion quality, visual quality, diversity, latency, and safety.

## Staged experiments
### Experiment 0 — Data and reproducibility
Build dataset manifests, rights review, deduplication, train/validation/test splits, and deterministic preprocessing. No model-quality claims.

### Experiment 1 — Small-scale learning proof
Train a small randomly initialized video model on a legally usable, narrowly scoped dataset. Validate loss behavior, data pipeline, checkpoint save/restore, and reproducibility.

### Experiment 2 — Short-clip generation
Measure whether the model can produce coherent short clips. Publish failure cases and limitations.

### Experiment 3 — Controllability
Test motion prompts, camera instructions, object persistence, and scene-level constraints.

### Experiment 4 — Multilingual conditioning
Evaluate prompt understanding separately by language. Do not claim language support without a measured test set.

### Experiment 5 — Production integration
Expose only validated model versions through an internal inference API and GPU worker. Record all output metadata and model version.

## Dataset governance
Only use datasets with documented rights and terms that permit the intended training and commercial use. Track source, license, consent where applicable, collection date, transformations, exclusions, and retention. Avoid private, scraped, or ambiguously licensed material. Do not ingest personal or biometric data without appropriate legal basis and consent.

## Evaluation gates
A model version cannot be labelled usable until:
- training and validation pipelines are reproducible;
- held-out evaluation data is separate from training;
- outputs are technically decodable and pass integrity checks;
- quality and temporal metrics are recorded;
- human review covers representative prompts and supported languages;
- safety and misuse testing is completed;
- known limitations are documented.

No benchmark numbers or capability claims should be invented.
