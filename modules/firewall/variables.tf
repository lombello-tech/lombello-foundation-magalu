variable "name" {
  description = "Name of the security group. Changing it replaces the group."
  type        = string
  nullable    = false
}

variable "description" {
  description = "Description of the security group. Changing it replaces the group."
  type        = string
  default     = "Managed by Terraform"
  nullable    = false
}

variable "rules" {
  description = <<-EOT
    What may pass, by name. Everything else is refused, in both directions.
    port_to makes a range that starts at port. Leave both out for icmp and icmpv6.
    Changing a rule replaces it, which closes it for a moment.
  EOT
  type = map(object({
    description = string
    direction   = string
    protocol    = string
    port        = optional(number)
    port_to     = optional(number)
    ranges      = set(string)
  }))
  nullable = false

  validation {
    condition     = alltrue([for r in values(var.rules) : contains(["ingress", "egress"], r.direction)])
    error_message = "direction must be ingress or egress."
  }

  validation {
    condition     = alltrue([for r in values(var.rules) : contains(["tcp", "udp", "icmp", "icmpv6"], r.protocol)])
    error_message = "protocol must be tcp, udp, icmp or icmpv6. A rule for every protocol is not accepted."
  }

  # Without a port, the platform would open all of them.
  validation {
    condition     = alltrue([for r in values(var.rules) : contains(["tcp", "udp"], r.protocol) == (r.port != null)])
    error_message = "tcp and udp need port. icmp and icmpv6 cannot have one."
  }

  validation {
    condition = alltrue([
      for r in values(var.rules) : r.port_to == null ? true : r.port == null ? false : r.port_to >= r.port
    ])
    error_message = "port_to needs port, and cannot be lower than it."
  }

  validation {
    condition = alltrue(flatten([
      for r in values(var.rules) : [for range in r.ranges : can(cidrhost(range, 0))]
    ])) && alltrue([for r in values(var.rules) : length(r.ranges) > 0])
    error_message = "ranges needs at least one network in CIDR form, such as 203.0.113.0/24."
  }

  # Wide ranges count as the world too: two halves would open everything.
  validation {
    condition = alltrue(flatten([
      for r in values(var.rules) : [
        for range in r.ranges : try(
          tonumber(split("/", range)[1]) >= (strcontains(range, ":") ? 32 : 16),
        false)
      ] if r.direction == "ingress" && !(r.protocol == "tcp" && contains([80, 443], coalesce(r.port, 0)) && coalesce(r.port_to, r.port, 0) == coalesce(r.port, 0)) && !startswith(r.protocol, "icmp")
    ]))
    error_message = "Only 80/tcp, 443/tcp and icmp may be open to the world. Give other ports, such as SSH, ranges of /16 (IPv4) or /32 (IPv6) at most."
  }
}
