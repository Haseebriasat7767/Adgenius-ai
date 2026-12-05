# Security and Data Governance

## Identity and access
- Require authenticated access for private workspaces and assets.
- Enforce workspace membership and role checks in the API.
- Apply PostgreSQL Row Level Security where browser-accessible data is used.
- Keep service credentials and signing keys server-side.

## Media and voice privacy
- Store uploads and generated media in private object storage by default.
- Use short-lived signed URLs.
- Encrypt sensitive data in transit and at rest.
- Never commit voice samples, private uploads, API keys, or model checkpoints to Git.
- Provide deletion and retention controls for personal media.
- Voice adaptation requires explicit, recorded authorization and identity checks appropriate to the risk.
- Record consent scope, date, verification method, expiry/revocation, and permitted use.
- A revoked voice consent must prevent new jobs using that voice profile.

## Dataset governance
- Record source, license, permitted use, consent status where applicable, collection date, and processing history.
- Reject data with unclear or incompatible rights.
- Keep train, validation, and test sets separated.
- Maintain exclusion and takedown procedures.

## Job and credit security
- Validate all job parameters on the server.
- Use idempotency keys and transactional credit reservations.
- Prevent users from reading or cancelling jobs belonging to other workspaces.
- Limit upload size, file types, job concurrency, and resource usage.
- Audit administrative and billing actions.

## Abuse prevention
- Add policy checks for disallowed content and impersonation.
- Do not enable cloning of another person's voice without explicit authorization.
- Add rate limits, anomaly monitoring, and reporting channels.
- Keep model capability claims aligned with tested releases.

## Incident readiness
- Rotate credentials after suspected exposure.
- Keep audit records for security-relevant actions.
- Define backup, restore, and deletion procedures before production launch.
