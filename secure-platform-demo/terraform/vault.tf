resource "vault_mount" "database" {
  path = "database"
  type = "database"
}

resource "vault_database_secrets_mount" "postgres" {
  depends_on = [vault_mount.database]

  path = vault_mount.database.path

  postgresql {
    name              = "postgres"
    connection_url    = var.postgres_connection_url
    username          = "postgres"
    password          = "postgres"
    allowed_roles     = ["app-role"]
    verify_connection = false
  }
}

resource "vault_database_secret_backend_role" "app_role" {
  backend             = vault_mount.database.path
  name                = "app-role"
  db_name             = vault_database_secrets_mount.postgres.postgresql[0].name
  creation_statements = [
    "CREATE ROLE \"{{name}}\" WITH LOGIN PASSWORD '{{password}}' VALID UNTIL '{{expiration}}';",
    "GRANT CONNECT ON DATABASE postgres TO \"{{name}}\";",
    "GRANT USAGE ON SCHEMA public TO \"{{name}}\";",
    "GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO \"{{name}}\";",
    "ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO \"{{name}}\";"
  ]
  default_ttl         = "30m"
  max_ttl             = "1h"
}

resource "vault_mount" "pki" {
  path                      = "pki"
  type                      = "pki"
  max_lease_ttl_seconds     = 86400
  default_lease_ttl_seconds = 3600
}

resource "vault_policy" "nomad_workload" {
  name = "nomad-workload"
  policy = <<EOT
path "database/creds/app-role" {
  capabilities = ["read"]
}

path "pki/issue/*" {
  capabilities = ["update"]
}
EOT
}
