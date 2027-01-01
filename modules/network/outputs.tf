output "vpc_id" {
  description = "ID of the VPC."
  value       = mgc_network_vpcs.this.id
}

output "subnet_ids" {
  description = "ID of each subnet, by name."
  value       = { for name, subnet in mgc_network_vpcs_subnets.this : name => subnet.id }
}
