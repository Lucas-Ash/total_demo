# Secure On-Prem Platform Demo

Single-host demo platform with **Ansible + Terraform + Vault + Consul + Nomad + PostgreSQL**.

## What this demonstrates

- Infrastructure as Code with Terraform
- Configuration management with Ansible
- Vault dynamic PostgreSQL credentials (no static app DB creds)
- Vault audit logging for secret issuance
- Consul ACLs and service intentions
- Nomad orchestration with canary-style rolling updates
- Consul Connect sidecar enabled for mTLS-ready service connectivity

## Project layout

```text
secure-platform-demo/
  ansible/
    bootstrap.yml
    inventory.ini
    roles/
      consul/
      vault/
      nomad/
      postgres/
  terraform/
    providers.tf
    main.tf
    vault.tf
    consul.tf
    nomad.tf
    variables.tf
    outputs.tf
  nomad-jobs/
    api.nomad.hcl
  app/
    Dockerfile
    app.py
    requirements.txt
  scripts/
    init-vault.sh
    reset.sh
  README.md
```

## Prerequisites

- Linux host (Ubuntu/Fedora)
- `ansible`, `terraform`, `jq`, `curl`
- Systemd available
- Local user with sudo privileges

## Execution order

### 1) Bootstrap host services

```bash
cd secure-platform-demo
ansible-playbook -i ansible/inventory.ini ansible/bootstrap.yml
```

This installs and starts:

- Consul (server, ACL enabled, Connect enabled)
- Vault (raft storage, local listener, UI)
- Nomad (server+client, ACL enabled, Vault+Consul wiring)
- PostgreSQL

### 2) Initialize and unseal Vault

```bash
./scripts/init-vault.sh
```

- Initializes vault if needed
- Unseals vault if sealed
- Enables file audit backend at `/var/log/vault/audit.log`
- Stores demo token and unseal key in `~/.secure-platform-demo/`

### 3) Bootstrap Consul and Nomad ACL bootstrap tokens

```bash
consul acl bootstrap | tee ~/.secure-platform-demo/consul-bootstrap.txt
nomad acl bootstrap | tee ~/.secure-platform-demo/nomad-bootstrap.txt
```

Extract tokens from those files and export env vars:

```bash
export TF_VAR_vault_token=$(cat ~/.secure-platform-demo/vault-root-token)
export TF_VAR_consul_http_token=$(awk '/SecretID/ {print $2}' ~/.secure-platform-demo/consul-bootstrap.txt)
export TF_VAR_nomad_token=$(awk '/Secret ID/ {print $3}' ~/.secure-platform-demo/nomad-bootstrap.txt)
```

### 4) Build local demo app image

```bash
docker build -t secure-platform-demo-api:1.0.0 app/
```

### 5) Apply Terraform

```bash
cd terraform
terraform init
terraform apply -auto-approve
```

Terraform configures:

- Vault DB secrets engine + `app-role` (TTL 30m/max 1h)
- Vault PKI mount
- Vault policy `nomad-workload`
- Consul service intention (allow `api` -> `postgres`)
- Nomad namespace `demo`
- Nomad job submission from `nomad-jobs/api.nomad.hcl`

## Verification commands

### Vault dynamic creds and TTL

```bash
vault read database/creds/app-role
```

### Vault audit log

```bash
sudo tail -n 20 /var/log/vault/audit.log
```

### Nomad allocation and job

```bash
nomad job status -namespace demo demo-api
```

### App endpoint

```bash
curl -s http://127.0.0.1:8000 | jq
```

Expected output includes current DB user, timestamp, and hostname.

## Secret rotation demo

1. Get current lease:

```bash
vault read database/creds/app-role
```

2. Revoke lease:

```bash
vault lease revoke <lease_id>
```

3. Restart allocation:

```bash
nomad job restart -namespace demo demo-api
```

4. Call app again and confirm `db_user` changed.

## Rolling update demo

1. Build updated image:

```bash
docker build -t secure-platform-demo-api:1.0.1 app/
```

2. Update image tag in `nomad-jobs/api.nomad.hcl`.
3. Re-run `terraform apply`.

Nomad will use the `update` stanza with canary and auto-promotion.

## Cleanup/reset

```bash
./scripts/reset.sh
```

## Enterprise scaling notes

The project is intentionally modular and can be extended toward:

- Terraform Cloud remote state + policy checks
- Vault Enterprise namespaces/replication
- Nomad Enterprise multi-tenancy
- Ansible Automation Platform workflow orchestration

No cloud provider tokens are required in this demo.
