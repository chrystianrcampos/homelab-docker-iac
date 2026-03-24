terraform {
  required_providers {
    docker = {
      source = "kreuzwerker/docker"
    }
  }
}

resource "docker_image" "samba" {
  name = "dperson/samba:latest"
}

resource "docker_container" "samba" {
  image   = docker_image.samba.image_id
  name    = "samba"
  restart = "unless-stopped"

  env = [
    "TZ=America/Sao_Paulo",
  ]

  network_mode = "host"

  command = [
    "-p",
    "-u", "admin;${var.samba_admin_password}",
    "-s", "privado;${var.samba_data_path}/private;yes;no;no;admin",
    "-s", "publico;${var.samba_data_path}/public;yes;no;yes",
  ]

  volumes {
    host_path      = var.samba_data_path
    container_path = var.samba_data_path
    read_only      = false
  }
}
