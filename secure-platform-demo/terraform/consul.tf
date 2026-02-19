resource "consul_acl_policy" "default_deny" {
  name        = "default-deny"
  description = "Default deny policy"
  rules       = <<-EOT
service_prefix "" {
  policy = "deny"
}
node_prefix "" {
  policy = "read"
}
EOT
}

resource "consul_config_entry" "api_to_postgres_intention" {
  kind = "service-intentions"
  name = "postgres"

  config_json = jsonencode({
    Sources = [
      {
        Name   = "api"
        Action = "allow"
      }
    ]
  })
}
