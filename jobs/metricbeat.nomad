job "metricbeat" {
  datacenters = ["dc1"]
  type        = "service"

  group "metricbeat-group" {
    count = 1

    task "metricbeat" {
      driver = "docker"
      user   = "root"

      config {
        image              = "metricbeat-local:9.0.3"
        force_pull         = false
        image_pull_timeout = "20m"

        privileged = true

        args = [
          "-e",
          "-c", "/usr/share/metricbeat/metricbeat.yml"
        ]

        volumes = [
          "/opt/metricbeat/metricbeat.yml:/usr/share/metricbeat/metricbeat.yml:ro"
        ]
      }

      resources {
        cpu    = 100
        memory = 128
      }

      service {
        name     = "metricbeat"
        provider = "nomad"
      }
    }
  }
}
