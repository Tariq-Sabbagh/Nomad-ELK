job "kibana" {
  datacenters = ["dc1"]
  type        = "service"

  group "kibana-group" {
    count = 1

    network {
      port "http" {
        static = 5601
      }
    }

    task "kibana" {
      driver = "docker"

      config {
        image              = "docker.elastic.co/kibana/kibana:9.0.3"
        force_pull         = false
        image_pull_timeout = "20m"

        ports = ["http"]
      }

      env = {
       
        "SERVER_HOST"        = "0.0.0.0"
        "SERVER_PORT"        = "5601"

      
        "ELASTICSEARCH_HOSTS" = "http://10.248.172.169:9200"

       
        "XPACK_SECURITY_ENABLED" = "false"
      }

      resources {
        cpu    = 500
        memory = 1024
      }

      service {
        name     = "kibana"
        port     = "http"
        provider = "nomad"
      }
    }
  }
}
