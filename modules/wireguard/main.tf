terraform {
  required_providers {
    docker = {
      source = "kreuzwerker/docker"
    }
  }
}

resource "docker_image" "wireguard" {
  name = "ghcr.io/wg-easy/wg-easy:14"
}

resource "docker_container" "wireguard" {
  image   = docker_image.wireguard.image_id
  name    = "wg-easy"
  restart = "unless-stopped"

  env = [
    "TZ=America/Sao_Paulo",
    "WG_HOST=${var.wg_host}",
    "PASSWORD_HASH=${var.wg_password_hash}",
    "WG_DEFAULT_DNS=${var.dns_server}",
    "WG_PORT=51820",
  ]

  ports {
    internal = 51820
    external = 51820
    protocol = "udp"
  }

  ports {
    internal = 51821
    external = 51821
    protocol = "tcp"
  }

  volumes {
    host_path      = var.wg_data_path
    container_path = "/etc/wireguard"
    read_only      = false
  }

  capabilities {
    add = ["CAP_NET_ADMIN", "CAP_SYS_MODULE"]
  }

  sysctls = {
    "net.ipv4.conf.all.src_valid_mark" = "1"
    "net.ipv4.ip_forward"              = "1"
  }
}
