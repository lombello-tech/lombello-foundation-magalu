mock_provider "mgc" {}

variables {
  name       = "example"
  cidr_block = "172.20.0.0/16"
  subnets = {
    public = { cidr_block = "172.20.0.0/24" }
  }
}

run "subnets_come_from_the_pool" {
  assert {
    condition     = mgc_network_vpcs_subnets.this["public"].subnetpool_id == mgc_network_subnetpools.this.id && mgc_network_subnetpools.this.cidr == "172.20.0.0/16"
    error_message = "The subnet must take its block from the pool of the module."
  }
  assert {
    condition     = mgc_network_vpcs_subnets.this["public"].name == "example-public" && output.subnet_ids["public"] == mgc_network_vpcs_subnets.this["public"].id
    error_message = "Subnets must be reachable by the name given."
  }
}

run "rejects_a_subnet_outside_the_pool" {
  command = plan
  variables {
    subnets = { public = { cidr_block = "172.21.0.0/24" } }
  }
  expect_failures = [var.subnets]
}

run "rejects_a_subnet_larger_than_the_pool" {
  command = plan
  variables {
    subnets = { public = { cidr_block = "172.16.0.0/12" } }
  }
  expect_failures = [var.subnets]
}

run "rejects_host_bits_in_a_subnet" {
  command = plan
  variables {
    subnets = { public = { cidr_block = "172.20.0.5/24" } }
  }
  expect_failures = [var.subnets]
}

run "rejects_no_subnets" {
  command = plan
  variables {
    subnets = {}
  }
  expect_failures = [var.subnets]
}

run "rejects_a_public_range" {
  command = plan
  variables {
    cidr_block = "8.8.0.0/16"
    subnets    = { public = { cidr_block = "8.8.0.0/24" } }
  }
  expect_failures = [var.cidr_block]
}
