# ADR 0001: GitHub-native AI-SDLC and docs-as-code

- **Status:** Accepted
- **Date:** 2026-12-23
- **Deciders:** Ed Hyde

## Context

This repository is a personal sandbox that should mirror enterprise AI-enabled software delivery practices on the Microsoft + GitHub stack, without the cost or ceremony of a full enterprise landing zone. Work must be handable to GitHub Copilot (IDE and cloud coding agent) with clear guardrails.

## Decision

1. **GitHub is the engineering plane.** Issues, pull requests, Actions, Codespaces, and Pages are the system of record for specs, code, CI, and operator docs.
2. **Docs-as-code is mandatory.** Behaviour changes update README, OpenAPI, and/or ADRs in the **same PR**. Copilot instructions encode this rule.
3. **Spec-driven issues feed the cloud agent.** The feature issue template captures context, acceptance criteria, API/integration impact, and docs impact so an agent can open a reviewable PR.
4. **Keyless Azure access.** Deployments use Entra ID OIDC federated credentials from GitHub Actions — no long-lived service-principal secrets in the repository.
5. **New Zealand English** (`en-NZ`) is used in documentation and comments for consistency with the owner's preference.

## Consequences

- Pull requests that change API or infrastructure without matching docs/contracts fail the cultural bar even if CI is green; reviewers should reject them.
- Agents have an explicit instruction file (`.github/copilot-instructions.md`) reducing ambiguous "drive-by" refactors.
- Azure credentials are never stored as repository secrets for deployment; variables hold client/tenant/subscription IDs only.
- Documentation is versioned with code and publishable via GitHub Pages.

## Alternatives considered

- **Wiki-only docs** — drifts from code; rejected.
- **Azure DevOps for boards/pipelines** — out of scope for this GitHub-first sandbox.
- **Stored Azure client secrets** — weaker security posture; rejected in favour of OIDC.
