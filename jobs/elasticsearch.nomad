job "elasticsearch" {
  datacenters = ["dc1"]
  type        = "service"

  group "es-group" {
    count = 1

    network {
      port "http" {
        static = 9200
      }
    }

    task "elasticsearch" {
      driver = "docker"

      config {
        image              = "docker.elastic.co/elasticsearch/elasticsearch:9.0.3"
        image_pull_timeout = "20m"
        force_pull         = false

        ports = ["http"]

        volumes = [
          "/opt/elasticsearch-data:/usr/share/elasticsearch/data"
        ]
      }


      env = {
        "discovery.type"         = "single-node"
        "xpack.security.enabled" = "false"
        "ES_JAVA_OPTS"           = "-Xms512m -Xmx512m"
      }

      resources {
        cpu    = 500
        memory = 1024
      }

      service {
        name     = "elasticsearch"
        port     = "http"
        provider = "nomad"
      }
    }
  }
}
