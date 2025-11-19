job "nginx-kibana" {
  datacenters = ["dc1"]
  type        = "service"

  group "nginx-group" {
    count = 1

    network {
      port "http" {
        static = 8888
      }
    }

    task "nginx" {
      driver = "docker"

      config {
        image              = "nginx:stable"
        force_pull         = false
        image_pull_timeout = "20m"

        ports = ["http"]


        volumes = [
          "/opt/nginx-kibana/nginx.conf:/etc/nginx/nginx.conf"
        ]
      }

      resources {
        cpu    = 100
        memory = 64
      }

      service {
        name     = "nginx-kibana"
        port     = "http"
        provider = "nomad"
      }
    }
  }
}