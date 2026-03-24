terraform {
  required_providers {
    docker = {
      source = "kreuzwerker/docker"
    }
  }
}

resource "docker_image" "motioneye" {
  name = "dontobi/motioneye.rpi:v1.4"
}

resource "docker_container" "motioneye" {
  image   = docker_image.motioneye.image_id
  name    = "motioneye"
  restart = "unless-stopped"

  env = [
    "TZ=America/Sao_Paulo",
    "UID=1000",
    "GID=1000",
  ]

  ports {
    internal = 8765
    external = 8765
    protocol = "tcp"
  }

  volumes {
    host_path      = "/etc/localtime"
    container_path = "/etc/localtime"
    read_only      = true
  }

  volumes {
    host_path      = var.motioneye_config_path
    container_path = "/etc/motioneye"
    read_only      = false
  }

  volumes {
    host_path      = var.motioneye_recordings_path
    container_path = "/var/lib/motioneye"
    read_only      = false
  }
}
