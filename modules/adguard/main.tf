terraform {
  required_providers {
    docker = {
      source = "kreuzwerker/docker"
    }
  }
}

resource "docker_image" "adguard" {
  name = "adguard/adguardhome:v0.107.73"
}

resource "docker_container" "adguard" {
  image   = docker_image.adguard.image_id
  name    = "adguard"
  restart = "unless-stopped"

  env = [
    "TZ=America/Sao_Paulo",
  ]

  ports {
    internal = 53
    external = 53
    protocol = "udp"
  }

  ports {
    internal = 53
    external = 53
    protocol = "tcp"
  }

  ports {
    internal = 3000
    external = 3000
    protocol = "tcp"
  }

  volumes {
    host_path      = var.adguard_work_path
    container_path = "/opt/adguardhome/work"
    read_only      = false
  }

  volumes {
    host_path      = var.adguard_conf_path
    container_path = "/opt/adguardhome/conf"
    read_only      = false
  }
}
