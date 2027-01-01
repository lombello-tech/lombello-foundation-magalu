mock_provider "mgc" {
  mock_resource "mgc_network_security_groups" {
    defaults = { id = "sg-ours" }
  }
  mock_data "mgc_network_vpcs_interface" {
    defaults = { security_groups = ["sg-ours"] }
  }
}

variables {
  api_key            = "offline"
  name               = "example"
  operator_ranges    = ["203.0.113.7/32"]
  ssh_public_key     = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIExampleExampleExampleExampleExampleExampleExa operator"
  machine_type       = "BV2-4-40"
  image              = "cloud-debian-13 LTS"
  backup_bucket_name = "example-backups"
}

run "composes" {
  assert {
    condition     = output.backup_bucket.name == "example-backups" && output.public_ipv4 != null
    error_message = "The outputs must carry what the operator needs next."
  }
}

run "rejects_a_zone_of_another_region" {
  command = plan
  variables {
    availability_zone = "br-ne1-a"
  }
  expect_failures = [var.availability_zone]
}
