variable "vault_addr" {
  type    = string
  default = "http://127.0.0.1:8200"
}

variable "vault_token" {
  type      = string
  sensitive = true
}

variable "consul_addr" {
  type    = string
  default = "127.0.0.1:8500"
}

variable "consul_http_token" {
  type      = string
  sensitive = true
}

variable "nomad_addr" {
  type    = string
  default = "http://127.0.0.1:4646"
}

variable "nomad_token" {
  type      = string
  sensitive = true
}

variable "postgres_connection_url" {
  type    = string
  default = "postgresql://{{username}}:{{password}}@127.0.0.1:5432/postgres?sslmode=disable"
}
