## Summary

<!-- What does this PR change, and why? Use New Zealand English. -->

## Verification checklist

- [ ] Unit / HTTP tests pass (`cd src && npm test`)
- [ ] Docs / OpenAPI / ADR updated in this PR for any behaviour change (or N/A noted below)
- [ ] OpenAPI contract still valid (`docs/openapi/orders-api.yaml`)
- [ ] Bicep templates validate (`az bicep build --file infra/main.bicep`)
- [ ] No secrets, connection strings, or subscription IDs hardcoded
- [ ] Sandbox Azure SKUs unchanged (Consumption / Basic only) unless ADR 0002 is updated

## Docs impact

<!-- List files updated under docs/ and README.md, or write "N/A — no behaviour/docs change". -->

## How to test

<!-- Exact commands or steps a reviewer can run. -->

## Notes for reviewers

<!-- Risks, follow-ups, or Copilot agent context. -->
