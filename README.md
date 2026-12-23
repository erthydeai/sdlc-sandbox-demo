# sdlc-sandbox-demo

Ed Hyde's isolated personal sandbox for **AI-enabled SDLC** on the Microsoft + GitHub stack: docs-as-code, GitHub Copilot / cloud agents, and Azure Integration Services mirrored on serverless, low-cost personal tiers.

## Architecture

```mermaid
flowchart LR
  subgraph eng["GitHub Engineering Plane"]
    Issues["Issues + Copilot cloud agent"]
    PRs["Pull requests"]
    Actions["GitHub Actions"]
    Pages["GitHub Pages docs"]
  end

  subgraph idp["Entra ID"]
    OIDC["OIDC federated credential"]
  end

  subgraph azure["Azure Integration Services sandbox"]
    APIM["APIM Consumption"]
    ACA["Container Apps Consumption\nOrder Intake API"]
    SB["Service Bus Basic"]
    EG["Event Grid Basic"]
    LA["Logic Apps Consumption"]
  end

  Issues --> PRs
  PRs --> Actions
  Actions -->|"keyless login"| OIDC
  OIDC --> azure
  APIM --> ACA
  ACA --> SB
  ACA --> EG
  EG --> LA
  Actions --> Pages
```

| Plane | Role |
| --- | --- |
| GitHub | Specs, Copilot agent PRs, CI, docs site, OIDC deploy |
| Entra ID | Federated identity for Actions → Azure (no long-lived secrets) |
| Azure | AIS + Container Apps on Consumption / Basic SKUs |

## Repository layout

```
.github/          Copilot instructions, issue/PR templates, workflows
.devcontainer/    Codespaces: Node 22, Azure CLI, Bicep, GitHub CLI
docs/             Docs-as-code (ADRs, OpenAPI, Pages entry)
src/              Sample Order Intake TypeScript API + tests
infra/            Bicep modules, APIM policy, OIDC bootstrap script
```

## Codespaces quickstart

1. Open this repository in GitHub Codespaces (devcontainer installs Node 22, Azure CLI, Bicep, and GitHub CLI).
2. Run the sample API:

   ```bash
   cd src
   npm ci
   npm test
   npm start
   ```

3. Probe locally:

   ```bash
   curl -s http://localhost:3000/health
   curl -s -X POST http://localhost:3000/orders \
     -H 'content-type: application/json' \
     -d '{"customerId":"cust-1","sku":"WIDGET-01","quantity":2}'
   curl -s 'http://localhost:3000/orders'
   curl -s 'http://localhost:3000/orders?customerId=cust-1'
   ```

   `GET /orders` lists orders newest-first, optionally filtered by an exact `customerId`.

## Azure OIDC bootstrap

Run once from **Azure Cloud Shell** (or any machine with Azure CLI + owner rights on the subscription):

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/erthydeai/sdlc-sandbox-demo/main/infra/scripts/bootstrap-oidc.sh)
# or, from a local clone:
./infra/scripts/bootstrap-oidc.sh
```

The script creates (or reuses) an Entra ID app registration, adds a GitHub OIDC federated credential for `erthydeai/sdlc-sandbox-demo`, grants the app access to the sandbox resource group, and prints three values to store as **GitHub Actions variables** (not secrets):

| Variable | Purpose |
| --- | --- |
| `AZURE_CLIENT_ID` | App registration client ID |
| `AZURE_TENANT_ID` | Entra tenant ID |
| `AZURE_SUBSCRIPTION_ID` | Target subscription |

Also create a GitHub Environment named `sandbox` (optional reviewers) before running deploy.

## Deploy sandbox (manual)

After OIDC variables are set:

1. Actions → **Deploy sandbox** → Run workflow.
2. Leave `do_deploy` unchecked for `what-if` only, or enable it to apply `infra/main.bicep`.

CI on every PR validates TypeScript tests, OpenAPI syntax, and Bicep build **without** Azure credentials.

## Demo walkthrough

1. Open a **Feature (spec-driven)** issue with clear acceptance criteria and docs/API impact.
2. Assign Copilot's cloud coding agent; it should follow `.github/copilot-instructions.md` and open a PR that updates code + docs together.
3. CI must pass (tests, OpenAPI, Bicep). Review and merge.
4. Optionally run **Deploy sandbox** for a what-if / apply against your personal subscription.
5. Browse docs on GitHub Pages after `docs-pages.yml` publishes `docs/`.

## Docs

- [Docs index](docs/index.md)
- [ADR 0001 — GitHub-native AI-SDLC](docs/adr/0001-github-native-ai-sdlc.md)
- [ADR 0002 — Azure Integration Services sandbox tiers](docs/adr/0002-azure-integration-services-sandbox-tiers.md)
- [Order Intake OpenAPI](docs/openapi/orders-api.yaml)

## Licence

MIT — personal sandbox for learning and demonstration.
