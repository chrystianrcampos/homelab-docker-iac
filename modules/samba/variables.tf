variable "samba_admin_password" {
  description = "Password for the Samba admin user"
  type        = string
  sensitive   = true
}

variable "samba_data_path" {
  description = "Host base path exposed via Samba"
  type        = string
}
