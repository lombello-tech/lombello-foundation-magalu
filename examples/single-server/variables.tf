variable "api_key" {
  description = "Magalu Cloud API key. Set it with TF_VAR_api_key. It is not stored in the state or in the plan."
  type        = string
  sensitive   = true
  ephemeral   = true
  nullable    = false
}

variable "region" {
  description = "Region of every resource."
  type        = string
  default     = "br-se1"
  nullable    = false
}

variable "availability_zone" {
  description = "Availability zone of the machine. It must belong to region."
  type        = string
  default     = "br-se1-a"
  nullable    = false

  validation {
    condition     = startswith(var.availability_zone, "${var.region}-")
    error_message = "availability_zone must belong to region, such as br-se1-a in br-se1."
  }
}

variable "name" {
  description = "Name of the resources."
  type        = string
  nullable    = false
}

variable "operator_ranges" {
  description = "Networks that may reach SSH, in CIDR form. A single address ends in /32."
  type        = set(string)
  nullable    = false
}

variable "ssh_public_key" {
  description = "Public Ed25519 key of the operator."
  type        = string
  nullable    = false
}

variable "machine_type" {
  description = "Machine type. This is what costs money every month: see the README."
  type        = string
  nullable    = false
}

variable "image" {
  description = "Exact image name of a Debian 13 in the region."
  type        = string
  nullable    = false
}

variable "backup_bucket_name" {
  description = "Name of the backup bucket, unique across the platform."
  type        = string
  nullable    = false
}
