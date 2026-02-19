job "demo-api" {
  datacenters = ["dc1"]
  namespace   = "demo"
  type        = "service"

  update {
    canary       = 1
    auto_promote = true
    max_parallel = 1
    stagger      = "15s"
  }

  group "api" {
    count = 1

    network {
      port "http" {
        static = 8000
      }
    }

    service {
      name = "api"
      port = "http"

      connect {
        sidecar_service {}
      }

      check {
        name     = "api-health"
        type     = "http"
        path     = "/"
        interval = "10s"
        timeout  = "2s"
      }
    }

    task "app" {
      driver = "docker"

      config {
        image = "secure-platform-demo-api:1.0.0"
        ports = ["http"]
      }

      vault {
        policies = ["nomad-workload"]
      }

      template {
        data = <<EOF_TEMPLATE
{{ with secret "database/creds/app-role" }}
DB_USER={{ .Data.username }}
DB_PASS={{ .Data.password }}
{{ end }}
DB_HOST=127.0.0.1
DB_PORT=5432
DB_NAME=postgres
EOF_TEMPLATE
        destination = "secrets/db.env"
        env         = true
      }

      env {
        PORT = "8000"
      }

      resources {
        cpu    = 300
        memory = 256
      }
    }
  }
}
