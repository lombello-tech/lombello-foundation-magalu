mock_provider "mgc" {
  mock_data "mgc_network_vpcs_interface" {
    defaults = {
      security_groups = ["sg-ours"]
    }
  }
}

variables {
  name              = "example"
  vpc_id            = "vpc-1"
  subnet_id         = "subnet-1"
  security_group_id = "sg-ours"
  ssh_public_key    = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIExampleExampleExampleExampleExampleExampleExa operator"
  machine_type      = "BV2-4-40"
  image             = "cloud-debian-13 LTS"
  availability_zone = "br-se1-a"
}

run "the_machine_uses_our_interface" {
  assert {
    condition     = mgc_virtual_machine_instances.this.network_interface_id == mgc_network_vpcs_interfaces.this.id
    error_message = "Without its own interface, the machine gets the default security group, which is open."
  }
  assert {
    condition     = mgc_network_security_groups_attach.this.interface_id == mgc_network_vpcs_interfaces.this.id && mgc_network_security_groups_attach.this.security_group_id == "sg-ours"
    error_message = "The security group must be on the interface of the machine."
  }
  assert {
    condition     = mgc_network_vpcs_interfaces.this.anti_spoofing && mgc_network_public_ips_attach.this.interface_id == mgc_network_vpcs_interfaces.this.id
    error_message = "The interface must refuse forged addresses and hold the public address."
  }
}

run "refuses_an_extra_security_group_later" {
  command = plan
  override_data {
    target = data.mgc_network_vpcs_interface.this
    values = { security_groups = ["sg-ours", "sg-default"] }
  }
  expect_failures = [data.mgc_network_vpcs_interface.this]
}

# A state of its own, so this is the first apply: the check runs before the machine exists.
run "refuses_an_extra_security_group_at_first" {
  state_key = "first"
  override_data {
    target = data.mgc_network_vpcs_interface.this
    values = { security_groups = ["sg-ours", "sg-default"] }
  }
  expect_failures = [data.mgc_network_vpcs_interface.this]
}

run "refuses_an_interface_without_security_group" {
  command = plan
  override_data {
    target = data.mgc_network_vpcs_interface.this
    values = { security_groups = [] }
  }
  expect_failures = [data.mgc_network_vpcs_interface.this]
}

run "rejects_a_private_key" {
  command = plan
  variables {
    ssh_public_key = "-----BEGIN OPENSSH PRIVATE KEY-----"
  }
  expect_failures = [var.ssh_public_key]
}

run "rejects_an_rsa_key" {
  command = plan
  variables {
    ssh_public_key = "ssh-rsa AAAAB3NzaC1yc2E operator"
  }
  expect_failures = [var.ssh_public_key]
}
