variable "name" {
  description = "Name of the machine, its interface and its SSH key."
  type        = string
  nullable    = false
}

variable "vpc_id" {
  description = "ID of the VPC."
  type        = string
  nullable    = false
}

variable "subnet_id" {
  description = "ID of the subnet."
  type        = string
  nullable    = false
}

variable "security_group_id" {
  description = "The only security group of the machine. Use the output of the firewall module, which waits for its rules."
  type        = string
  nullable    = false
}

variable "ssh_public_key" {
  description = "Public half of the operator's SSH key. The private half never comes near Terraform."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^(ssh-ed25519|sk-ssh-ed25519@openssh\\.com) [A-Za-z0-9+/=]+( .*)?$", trimspace(var.ssh_public_key)))
    error_message = "ssh_public_key must be a public Ed25519 key: one line that starts with ssh-ed25519 or sk-ssh-ed25519@openssh.com."
  }
}

variable "machine_type" {
  description = "Machine type, such as BV2-4-40 (2 vCPUs, 4 GB, 40 GB). This is the paid resource: see costs in the README."
  type        = string
  nullable    = false
}

variable "image" {
  description = "Image name, such as cloud-debian-13 LTS. Changing it plans a new machine, which prevent_destroy refuses."
  type        = string
  nullable    = false
}

variable "availability_zone" {
  description = "Availability zone, such as br-se1-a."
  type        = string
  nullable    = false
}
