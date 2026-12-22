variable "yc_cloud_id" {
  type = string
}

variable "yc_folder_id" {
  type = string
}

variable "ssh_public_key_path" {
  type    = string
  default = "/home/nekoyo/.ssh/id_ed25519.pub"
}

variable "mysql_password" {
  type      = string
  sensitive = true
}

variable "vm_image_id" {
  type = string
}
