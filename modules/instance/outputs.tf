output "id" {
  description = "ID of the machine."
  value       = mgc_virtual_machine_instances.this.id
}

output "public_ipv4" {
  description = "Public address for the A record. It survives a rebuild of the machine."
  value       = mgc_network_public_ips.this.public_ip
}

output "interface_id" {
  description = "ID of the network interface."
  value       = mgc_network_vpcs_interfaces.this.id
}
