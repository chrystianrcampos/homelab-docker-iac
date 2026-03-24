variable "ssh_host" {
  description = "IP or hostname of the Docker host"
  type        = string
}

variable "ssh_user" {
  description = "SSH user for the Docker host"
  type        = string
  default     = "dietpi"
}

variable "ssh_port" {
  description = "SSH port of the Docker host"
  type        = number
  default     = 22
}

# WireGuard
variable "wg_host" {
  description = "Public hostname for WireGuard"
  type        = string
}

variable "wg_password_hash" {
  description = "Bcrypt password hash for wg-easy web UI"
  type        = string
  sensitive   = true
}

variable "wg_data_path" {
  description = "Host path for WireGuard config bind mount"
  type        = string
  default     = "/mnt/wd2tb/private/wireguard"
}

# Samba
variable "samba_admin_password" {
  description = "Password for the Samba admin user"
  type        = string
  sensitive   = true
}

variable "samba_data_path" {
  description = "Host base path exposed via Samba"
  type        = string
  default     = "/mnt/wd2tb"
}

# MotionEye
variable "motioneye_config_path" {
  description = "Host path for MotionEye config files"
  type        = string
  default     = "/mnt/wd2tb/private/cameras/configs"
}

variable "motioneye_recordings_path" {
  description = "Host path for MotionEye recordings"
  type        = string
  default     = "/mnt/wd2tb/private/cameras/recordings"
}

# AdGuard
variable "adguard_work_path" {
  description = "Host path for AdGuard Home work directory"
  type        = string
  default     = "/mnt/wd2tb/private/adguard/work"
}

variable "adguard_conf_path" {
  description = "Host path for AdGuard Home config directory"
  type        = string
  default     = "/mnt/wd2tb/private/adguard/conf"
}
