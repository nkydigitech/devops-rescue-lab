variable "ssh_cidr" {
  description = "Public IPv4 address of the Ansible controller, with a /32 prefix."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_cidr)) && endswith(var.ssh_cidr, "/32")
    error_message = "Supply a single IPv4 address with a /32 prefix."
  }
}

variable "public_key_path" {
  description = "Local path to the SSH public key to register with EC2."
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "instance_type" {
  description = "Ubuntu x86_64 compatible instance type available in your account."
  type        = string
  default     = "t3.micro"
}
