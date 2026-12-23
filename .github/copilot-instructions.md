# Copilot & cloud agent instructions

This repository is Ed Hyde's personal AI-enabled SDLC sandbox on the Microsoft + GitHub stack. Prefer small, reviewable changes that keep docs, contracts, and infrastructure in sync with behaviour.

## Language and tone

- Use New Zealand English (`en-NZ`) in documentation, comments, commit messages, and PR descriptions (organise, behaviour, artefact, realise).
- Keep prose concise and operational. Avoid marketing fluff.

## TypeScript conventions (`src/`)

- Target Node.js 22 with ES modules (`"type": "module"`).
- Prefer explicit types at public boundaries; keep internal helpers lean.
- Match the OpenAPI contract in `docs/openapi/orders-api.yaml` — do not invent endpoints or response shapes without updating the contract in the same change.
- Prefer in-memory or fake dependencies in unit/HTTP tests so CI needs no Azure credentials or live services.
- Do not hardcode secrets, connection strings, or subscription IDs. Read configuration from environment variables.

## Bicep conventions (`infra/`)

- Keep modules focused and parameterised. Prefer `infra/modules/*.bicep` over monolithic templates.
- Stay on sandbox-safe / serverless tiers only:
  - API Management: **Consumption**
  - Logic Apps: **Consumption** (Standard workflows are out of scope)
  - Service Bus: **Basic**
  - Event Grid: **Basic** topics
  - Azure Container Apps: **Consumption** workload profile
- Name resources with a short, unique suffix parameter so personal sandboxes do not collide.
- Never embed secrets in Bicep or parameter files. Use Key Vault references or runtime identity when secrets are required later.

## Docs-as-code (mandatory)

Behaviour changes must update the matching artefacts in the **same PR**:

| Change type | Update |
| --- | --- |
| API behaviour or schema | `docs/openapi/orders-api.yaml` and tests |
| Architecture / process decision | `docs/adr/` (new or amended ADR) |
| Operator or onboarding steps | `README.md` and/or `docs/index.md` |
| Azure topology or SKU | `infra/` modules and ADR 0002 if tiers change |

If a change has no docs impact, say so explicitly in the PR checklist.

## Security and secrets

- Never commit `.env`, credentials, certificates, or personal access tokens.
- GitHub Actions must use keyless Azure OIDC (`azure/login` with `id-token: write`). Do not introduce long-lived Azure service-principal secrets.
- Prefer least-privilege RBAC scoped to the sandbox resource group.

## PR expectations for the cloud agent

When handing work to Copilot's cloud coding agent from a feature issue:

1. Implement the acceptance criteria with tests that pass locally (`npm test` in `src/`).
2. Keep OpenAPI, README/docs, and Bicep aligned with the behaviour change.
3. Leave a clear PR summary: what changed, how to verify, and any follow-up for Ed.
4. Do not deploy Azure resources from a PR workflow — deployment is manual via `deploy-sandbox.yml`.
