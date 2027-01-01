variable "name" {
  description = "Name of the VPC and prefix of its subnets. Changing it replaces them."
  type        = string
  nullable    = false
}

variable "description" {
  description = "Description of each resource. Changing it replaces the pool and the subnets."
  type        = string
  default     = "Managed by Terraform"
  nullable    = false
}

variable "cidr_block" {
  description = "Private IPv4 range that the subnets take their blocks from."
  type        = string
  nullable    = false

  validation {
    condition     = try(cidrsubnet(var.cidr_block, 0, 0) == var.cidr_block, false) && can(regex("^(10\\.|192\\.168\\.|172\\.(1[6-9]|2[0-9]|3[01])\\.)", var.cidr_block))
    error_message = "cidr_block must be a private IPv4 network, such as 172.20.0.0/16, with no host bits."
  }
}

variable "subnets" {
  description = "Subnets by name. The name is the Terraform address, so adding one never moves another."
  type = map(object({
    cidr_block        = string
    availability_zone = optional(string)
  }))
  nullable = false

  validation {
    condition     = length(var.subnets) > 0
    error_message = "subnets needs at least one entry."
  }

  # Same first address after cutting the subnet to the length of the pool.
  validation {
    condition = alltrue([
      for s in values(var.subnets) : try(
        cidrsubnet(s.cidr_block, 0, 0) == s.cidr_block &&
        tonumber(split("/", s.cidr_block)[1]) >= tonumber(split("/", var.cidr_block)[1]) &&
        cidrsubnet("${split("/", s.cidr_block)[0]}/${split("/", var.cidr_block)[1]}", 0, 0) == var.cidr_block,
      false)
    ])
    error_message = "Each subnet must be a block inside cidr_block."
  }
}

variable "dns_nameservers" {
  description = "DNS servers given to the machines. Null keeps the ones of the platform."
  type        = list(string)
  default     = null
}
