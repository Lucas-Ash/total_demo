output "nomad_namespace" {
  value = nomad_namespace.demo.name
}

output "vault_policy" {
  value = vault_policy.nomad_workload.name
}

output "intention_name" {
  value = consul_config_entry.api_to_postgres_intention.name
}
