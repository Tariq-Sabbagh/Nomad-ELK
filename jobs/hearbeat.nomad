job "heartbeat" {
  datacenters = ["dc1"]
  type        = "service"

  group "heartbeat-group" {
    count = 1

    task "heartbeat" {
      driver = "docker"
      user   = "root"

      config {
        image              = "heartbeat-local:9.0.3"
        force_pull         = false
        image_pull_timeout = "20m"

        privileged = true

        args = [
          "--strict.perms=false",
          "-e",
          "-c", "/usr/share/heartbeat/heartbeat.yml"
        ]

        volumes = [
          "/opt/heartbeat/heartbeat.yml:/usr/share/heartbeat/heartbeat.yml:ro"
        ]
      }

      resources {
        cpu    = 100
        memory = 128
      }

      service {
        name     = "heartbeat"
        provider = "nomad"
      }
    }
  }
}
