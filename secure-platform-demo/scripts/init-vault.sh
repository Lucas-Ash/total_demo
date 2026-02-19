#!/usr/bin/env bash
set -euo pipefail

export VAULT_ADDR="${VAULT_ADDR:-http://127.0.0.1:8200}"
STATE_DIR="${STATE_DIR:-$HOME/.secure-platform-demo}"
mkdir -p "$STATE_DIR"
INIT_FILE="$STATE_DIR/vault-init.json"
TOKEN_FILE="$STATE_DIR/vault-root-token"
UNSEAL_FILE="$STATE_DIR/vault-unseal-key"

if vault status -format=json | jq -e '.initialized == true' >/dev/null; then
  echo "Vault already initialized"
else
  echo "Initializing Vault"
  vault operator init -format=json -key-shares=1 -key-threshold=1 | tee "$INIT_FILE" >/dev/null
  jq -r '.unseal_keys_b64[0]' "$INIT_FILE" > "$UNSEAL_FILE"
  jq -r '.root_token' "$INIT_FILE" > "$TOKEN_FILE"
  chmod 600 "$INIT_FILE" "$UNSEAL_FILE" "$TOKEN_FILE"
fi

if vault status -format=json | jq -e '.sealed == true' >/dev/null; then
  vault operator unseal "$(cat "$UNSEAL_FILE")" >/dev/null
  echo "Vault unsealed"
else
  echo "Vault already unsealed"
fi

export VAULT_TOKEN="$(cat "$TOKEN_FILE")"
if vault audit list -format=json | jq -e '."file/"' >/dev/null; then
  echo "Audit device already enabled"
else
  vault audit enable file file_path=/var/log/vault/audit.log
  echo "Enabled file audit logging"
fi

echo "Root token stored at $TOKEN_FILE"
