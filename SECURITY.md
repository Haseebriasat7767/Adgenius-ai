# Security Policy

## Supported releases
Security fixes are applied to the current default branch. There is no production release yet.

## Reporting a vulnerability
Do not open a public issue for a suspected vulnerability. Contact the repository owner privately through the GitHub profile at https://github.com/Haseebriasat7767 and include the affected component and commit or deployment, impact and realistic attack scenario, minimal reproduction steps or proof of concept, and any suggested mitigation.

Do not include real user media, voice samples, credentials, access tokens, or private personal data in a report.

## Response expectations
The maintainer will acknowledge reports as soon as reasonably possible, validate the issue, coordinate a fix, and publish a security advisory when appropriate. No fixed response-time SLA is promised while the project is pre-release.

## Safe-harbor expectations
Researchers should avoid accessing other users' data, service disruption, persistence, destructive testing, and public disclosure before a coordinated fix.

## Credential handling
Never commit credentials, private keys, service-role keys, database URLs with passwords, private voice samples, datasets, or model checkpoints. If a credential is exposed, revoke or rotate it immediately; deleting it from Git history is not a substitute for revocation.
