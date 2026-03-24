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
}

variable "dns_server" {
  description = "DNS server IP pushed to WireGuard clients"
  type        = string
}
