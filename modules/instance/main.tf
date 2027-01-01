# The interface comes first and on its own. A machine created without one gets the
# default security group of the VPC, which allows all inbound traffic.
resource "mgc_network_vpcs_interfaces" "this" {
  name              = var.name
  vpc_id            = var.vpc_id
  subnet_ids        = [var.subnet_id]
  availability_zone = var.availability_zone
  anti_spoofing     = true
}

resource "mgc_network_security_groups_attach" "this" {
  interface_id      = mgc_network_vpcs_interfaces.this.id
  security_group_id = var.security_group_id
}

# What the platform says is attached, not what we asked for. Rules of every group add up,
# so one extra group is enough to open the machine.
data "mgc_network_vpcs_interface" "this" {
  id         = mgc_network_vpcs_interfaces.this.id
  depends_on = [mgc_network_security_groups_attach.this]

  lifecycle {
    postcondition {
      condition     = try(toset(self.security_groups) == toset([var.security_group_id]), false)
      error_message = "The interface must have only the security group of this module. Groups found: ${join(", ", coalesce(self.security_groups, []))}."
    }
  }
}

resource "mgc_ssh_keys" "this" {
  name = var.name
  key  = var.ssh_public_key
}

resource "mgc_virtual_machine_instances" "this" {
  name                 = var.name
  machine_type         = var.machine_type
  image                = var.image
  availability_zone    = var.availability_zone
  ssh_key_name         = mgc_ssh_keys.this.name
  network_interface_id = mgc_network_vpcs_interfaces.this.id

  # Nothing starts before the check above.
  depends_on = [data.mgc_network_vpcs_interface.this]

  lifecycle {
    # Most changes replace the machine, and its disk goes with it.
    prevent_destroy = true
  }
}

resource "mgc_network_public_ips" "this" {
  vpc_id      = var.vpc_id
  description = var.name

  lifecycle {
    # DNS points here. Losing the address takes the site down until DNS changes.
    prevent_destroy = true
  }
}

# The address arrives after the machine exists, and the firewall before both.
resource "mgc_network_public_ips_attach" "this" {
  public_ip_id = mgc_network_public_ips.this.id
  interface_id = mgc_network_vpcs_interfaces.this.id
  depends_on   = [mgc_virtual_machine_instances.this]
}
