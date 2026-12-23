# sdlc-sandbox-demo documentation

Docs-as-code entry point for this personal AI-enabled SDLC sandbox. Published via GitHub Pages from the `docs/` folder.

## Start here

- [Repository README](../README.md) — overview, architecture diagram, Codespaces and OIDC bootstrap
- [Order Intake API contract](openapi/orders-api.yaml) — OpenAPI 3.1

## Architecture decision records

| ADR | Title |
| --- | --- |
| [0001](adr/0001-github-native-ai-sdlc.md) | GitHub-native AI-SDLC and docs-as-code |
| [0002](adr/0002-azure-integration-services-sandbox-tiers.md) | Azure Integration Services sandbox tiers |

## Engineering plane

| Artefact | Purpose |
| --- | --- |
| `.github/copilot-instructions.md` | Guardrails for Copilot and the cloud coding agent |
| `.github/ISSUE_TEMPLATE/feature.yml` | Spec-driven feature issues ready for the agent |
| `.github/workflows/ci.yml` | Build, test, OpenAPI + Bicep validation |
| `.github/workflows/deploy-sandbox.yml` | Manual OIDC what-if / deploy |
| `.github/workflows/docs-pages.yml` | Publish this site |

## Sample service

The Order Intake API lives under `src/` and implements:

- `GET /health`
- `POST /orders`
- `GET /orders`
- `GET /orders/{id}`

Keep the OpenAPI contract, tests, and implementation aligned in the same pull request whenever behaviour changes.
