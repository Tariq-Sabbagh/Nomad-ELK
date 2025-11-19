job "filebeat" {
  datacenters = ["dc1"]
  type        = "service"

  group "filebeat-group" {
    count = 1

    task "filebeat" {
      driver = "docker"
      user   = "root"

      config {
        image              = "filebeat-local:9.0.3"
        force_pull         = false
        image_pull_timeout = "20m"

        privileged = true

        args = [
          "-e",
          "-c", "/usr/share/filebeat/filebeat.yml"
        ]

        volumes = [
          "/opt/filebeat/filebeat.yml:/usr/share/filebeat/filebeat.yml:ro",
          "/var/log:/var/log:ro"
        ]
      }

      resources {
        cpu    = 100
        memory = 128
      }

      service {
        name     = "filebeat"
        provider = "nomad"
      }
    }
  }
}
