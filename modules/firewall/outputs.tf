output "security_group_id" {
  description = "ID of the security group. It is known only after every rule exists, so nothing starts behind a half-built firewall."
  value       = mgc_network_security_groups.this.id
  depends_on  = [mgc_network_security_groups_rules.this]
}
