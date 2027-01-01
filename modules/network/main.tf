resource "mgc_network_vpcs" "this" {
  name        = var.name
  description = var.description
}

# A pool is the address space that the subnets take their blocks from.
resource "mgc_network_subnetpools" "this" {
  name        = var.name
  description = var.description
  cidr        = var.cidr_block
}

resource "mgc_network_vpcs_subnets" "this" {
  for_each = var.subnets

  name              = "${var.name}-${each.key}"
  description       = var.description
  vpc_id            = mgc_network_vpcs.this.id
  subnetpool_id     = mgc_network_subnetpools.this.id
  cidr_block        = each.value.cidr_block
  ip_version        = "IPv4"
  availability_zone = each.value.availability_zone
  dns_nameservers   = var.dns_nameservers
}
