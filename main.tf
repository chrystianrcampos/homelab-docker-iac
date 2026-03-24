terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "3.9.0"
    }
  }

  backend "s3" {
    bucket = "homelab-docker-iac"
    key    = "terraform/terraform.tfstate"
    region = "auto"

    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    force_path_style            = true
  }
}

provider "docker" {
  host = "ssh://homelab"
}

module "adguard" {
  source = "./modules/adguard"

  adguard_work_path = var.adguard_work_path
  adguard_conf_path = var.adguard_conf_path
}

module "wireguard" {
  source = "./modules/wireguard"

  wg_host          = var.wg_host
  wg_password_hash = var.wg_password_hash
  wg_data_path     = var.wg_data_path
  dns_server       = var.ssh_host
}

module "samba" {
  source = "./modules/samba"

  samba_admin_password = var.samba_admin_password
  samba_data_path      = var.samba_data_path
}

module "motioneye" {
  source = "./modules/motioneye"

  motioneye_config_path     = var.motioneye_config_path
  motioneye_recordings_path = var.motioneye_recordings_path
}
