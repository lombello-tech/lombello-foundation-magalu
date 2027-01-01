output "public_ipv4" {
  description = "Address for the A record. Do not create an AAAA record: inbound IPv6 is closed."
  value       = module.server.public_ipv4
}

output "backup_bucket" {
  description = "Name and region of the backup bucket."
  value = {
    name   = module.backups.name
    region = module.backups.region
  }
}
