# The default rules of the platform allow all inbound traffic.
# Rules add up, so leaving them would cancel everything below.
resource "mgc_network_security_groups" "this" {
  name                  = var.name
  description           = var.description
  disable_default_rules = true
}

locals {
  # One platform rule per address range. The key keeps the others still when a range changes.
  rules = merge([
    for name, rule in var.rules : {
      for range in rule.ranges : "${name}/${range}" => merge(rule, {
        range     = range
        ethertype = strcontains(range, ":") ? "IPv6" : "IPv4"
      })
    }
  ]...)
}

resource "mgc_network_security_groups_rules" "this" {
  for_each = local.rules

  security_group_id = mgc_network_security_groups.this.id
  description       = each.value.description
  direction         = each.value.direction
  ethertype         = each.value.ethertype
  protocol          = each.value.protocol
  port_range_min    = each.value.port
  port_range_max    = each.value.port == null ? null : coalesce(each.value.port_to, each.value.port)
  remote_ip_prefix  = each.value.range
}
