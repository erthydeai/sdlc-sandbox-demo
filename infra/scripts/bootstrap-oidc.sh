#!/usr/bin/env bash
# Idempotent bootstrap: Entra ID app + GitHub OIDC federated credential for
# erthydeai/sdlc-sandbox-demo. Designed to run in Azure Cloud Shell.
set -euo pipefail

REPO="${GITHUB_REPO:-erthydeai/sdlc-sandbox-demo}"
APP_NAME="${APP_NAME:-sp-github-sdlc-sandbox-demo}"
RG_NAME="${RG_NAME:-rg-sdlc-sandbox}"
LOCATION="${LOCATION:-australiaeast}"
BRANCH="${BRANCH:-main}"
ENV_NAME="${ENV_NAME:-sandbox}"

echo "==> Checking Azure CLI login"
az account show >/dev/null

SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
TENANT_ID="$(az account show --query tenantId -o tsv)"

echo "==> Ensuring resource group ${RG_NAME} in ${LOCATION}"
az group create --name "${RG_NAME}" --location "${LOCATION}" --output none

echo "==> Ensuring Entra ID application ${APP_NAME}"
APP_ID="$(az ad app list --display-name "${APP_NAME}" --query '[0].appId' -o tsv)"
if [[ -z "${APP_ID}" || "${APP_ID}" == "null" ]]; then
  APP_ID="$(az ad app create --display-name "${APP_NAME}" --query appId -o tsv)"
  echo "    Created app registration ${APP_ID}"
else
  echo "    Reusing app registration ${APP_ID}"
fi

echo "==> Ensuring service principal"
SP_OBJECT_ID="$(az ad sp list --filter "appId eq '${APP_ID}'" --query '[0].id' -o tsv)"
if [[ -z "${SP_OBJECT_ID}" || "${SP_OBJECT_ID}" == "null" ]]; then
  SP_OBJECT_ID="$(az ad sp create --id "${APP_ID}" --query id -o tsv)"
  echo "    Created service principal ${SP_OBJECT_ID}"
else
  echo "    Reusing service principal ${SP_OBJECT_ID}"
fi

echo "==> Assigning Contributor on ${RG_NAME} (idempotent)"
RG_ID="$(az group show --name "${RG_NAME}" --query id -o tsv)"
EXISTING_ROLE="$(az role assignment list \
  --assignee-object-id "${SP_OBJECT_ID}" \
  --assignee-principal-type ServicePrincipal \
  --scope "${RG_ID}" \
  --role Contributor \
  --query '[0].id' -o tsv || true)"
if [[ -z "${EXISTING_ROLE}" || "${EXISTING_ROLE}" == "null" ]]; then
  az role assignment create \
    --assignee-object-id "${SP_OBJECT_ID}" \
    --assignee-principal-type ServicePrincipal \
    --role Contributor \
    --scope "${RG_ID}" \
    --output none
  echo "    Role assignment created"
else
  echo "    Role assignment already present"
fi

create_federated_credential() {
  local name="$1"
  local subject="$2"
  local existing
  existing="$(az ad app federated-credential list --id "${APP_ID}" --query "[?name=='${name}'].name | [0]" -o tsv || true)"
  if [[ -n "${existing}" && "${existing}" != "null" ]]; then
    echo "    Federated credential '${name}' already exists"
    return
  fi

  local tmp
  tmp="$(mktemp)"
  cat >"${tmp}" <<EOF
{
  "name": "${name}",
  "issuer": "https://token.actions.githubusercontent.com",
  "subject": "${subject}",
  "description": "GitHub Actions OIDC for ${REPO}",
  "audiences": ["api://AzureADTokenExchange"]
}
EOF
  az ad app federated-credential create --id "${APP_ID}" --parameters @"${tmp}" --output none
  rm -f "${tmp}"
  echo "    Created federated credential '${name}'"
}

echo "==> Ensuring GitHub OIDC federated credentials"
create_federated_credential "github-main" "repo:${REPO}:ref:refs/heads/${BRANCH}"
create_federated_credential "github-env-${ENV_NAME}" "repo:${REPO}:environment:${ENV_NAME}"

cat <<EOF

========================================================================
Bootstrap complete. Add these as GitHub Actions *variables* (not secrets)
on ${REPO} (Settings → Secrets and variables → Actions → Variables),
and create a GitHub Environment named '${ENV_NAME}'.

  AZURE_CLIENT_ID=${APP_ID}
  AZURE_TENANT_ID=${TENANT_ID}
  AZURE_SUBSCRIPTION_ID=${SUBSCRIPTION_ID}

Resource group: ${RG_NAME}
========================================================================
EOF
