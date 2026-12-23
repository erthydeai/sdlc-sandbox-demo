# ADR 0002: Azure Integration Services sandbox tiers

- **Status:** Accepted
- **Date:** 2026-12-23
- **Deciders:** Ed Hyde

## Context

The sandbox should demonstrate an enterprise-shaped Azure Integration Services (AIS) topology — API Management, messaging, events, orchestration, and a containerised API — while keeping **idle spend near zero** on a personal subscription.

## Decision

Use only low-cost / serverless SKUs in `infra/`:

| Capability | SKU / tier | Rationale |
| --- | --- | --- |
| API Management | **Consumption** | Pay per call; no reserved capacity |
| Logic Apps | **Consumption** | Workflow runs billed per action; no always-on ISE/Standard plan |
| Service Bus | **Basic** namespace | Queues only, lowest messaging tier |
| Event Grid | **Basic** topic | Pay per operation |
| Container Apps | **Consumption** workload profile | Scale to zero when idle |
| Log Analytics | Optional, minimal retention when enabled | Observability without Premium workspace features |

Bicep modules must not introduce Premium, Dedicated, Standard (Logic Apps), or VNet-injection SKUs unless this ADR is amended.

## Consequences

- Feature parity with enterprise AIS is intentionally incomplete (for example: no APIM Developer/Premium policies that require VNet, no Service Bus topics/sessions on Basic).
- Idle cost stays close to zero; demos incur usage-based charges only when exercised.
- CI can validate Bicep syntax without deploying; real deploy remains a manual `workflow_dispatch` against the `sandbox` environment.
- Future production-like experiments require a new ADR and explicit SKU parameter changes.

## Alternatives considered

- **APIM Developer tier** — fixed monthly cost even when idle; rejected for personal sandbox.
- **Logic Apps Standard** — always-on compute; rejected.
- **Service Bus Standard/Premium** — needed for topics/sessions; deferred until a demo requires them.
