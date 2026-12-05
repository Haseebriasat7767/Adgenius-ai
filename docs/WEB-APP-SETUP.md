# AdGenius AI web app — first implementation

## Run locally

Requirements: Node.js 20 or newer and npm.

```bash
npm install
npm run dev
```

Open http://localhost:3000.

To create a production build:

```bash
npm run build
npm run start
```

## What is implemented

- Responsive Film Studio shell and navigation.
- Empty-state project library (no seeded/demo projects).
- Create-project dialog with title, format, target duration and primary language.
- Project filtering in the current browser session.
- Explicit notice that original video generation is still in research and is not available.
- Root workspace scripts and a GitHub Actions build workflow.

## Important limitations

This is the first frontend milestone, not a production SaaS release.

- Project drafts currently live only in React/browser memory and are lost on refresh.
- Authentication, workspace persistence, database/API, file uploads, billing and credit ledger are not connected.
- Model research and inference workers are not implemented by this UI commit.
- No video generation is claimed or simulated.

## Next implementation milestone

Connect a real authentication provider and PostgreSQL API, enforce workspace-level authorization, and persist projects/scripts/scenes/shots. Do not enable generation until an original AdGenius model produces validated outputs.
