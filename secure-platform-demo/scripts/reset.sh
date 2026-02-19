#!/usr/bin/env bash
set -euo pipefail

export VAULT_ADDR="${VAULT_ADDR:-http://127.0.0.1:8200}"
STATE_DIR="${STATE_DIR:-$HOME/.secure-platform-demo}"

echo "Stopping Nomad job (if exists)..."
nomad job stop -purge -namespace demo demo-api || true

echo "Disabling Vault mounts and policy (if exist)..."
export VAULT_TOKEN="${VAULT_TOKEN:-$(cat "$STATE_DIR/vault-root-token" 2>/dev/null || true)}"
[ -n "${VAULT_TOKEN}" ] && vault secrets disable database || true
[ -n "${VAULT_TOKEN}" ] && vault secrets disable pki || true
[ -n "${VAULT_TOKEN}" ] && vault policy delete nomad-workload || true

echo "Clearing Terraform state..."
rm -f terraform/.terraform.lock.hcl
rm -rf terraform/.terraform terraform/terraform.tfstate terraform/terraform.tfstate.backup

echo "Reset complete"
