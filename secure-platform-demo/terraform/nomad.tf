resource "nomad_job" "api" {
  jobspec = file("${path.module}/../nomad-jobs/api.nomad.hcl")

  hcl2 {
    enabled  = true
    vars     = {}
    allow_fs = true
  }

  detach = false
}
