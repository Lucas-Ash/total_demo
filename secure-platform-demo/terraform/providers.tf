terraform {
  required_version = ">= 1.5.0"
  required_providers {
    vault = {
      source  = "hashicorp/vault"
      version = "~> 4.3"
    }
    consul = {
      source  = "hashicorp/consul"
      version = "~> 2.21"
    }
    nomad = {
      source  = "hashicorp/nomad"
      version = "~> 2.3"
    }
  }
}

provider "vault" {
  address = var.vault_addr
  token   = var.vault_token
}

provider "consul" {
  address    = var.consul_addr
  token      = var.consul_http_token
  datacenter = "dc1"
}

provider "nomad" {
  address = var.nomad_addr
  secret_id = var.nomad_token
}
