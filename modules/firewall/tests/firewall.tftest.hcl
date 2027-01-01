mock_provider "mgc" {}

variables {
  name = "example"
  rules = {
    web = {
      description = "Site"
      direction   = "ingress"
      protocol    = "tcp"
      port        = 443
      ranges      = ["0.0.0.0/0"]
    }
    ssh = {
      description = "Operator"
      direction   = "ingress"
      protocol    = "tcp"
      port        = 22
      ranges      = ["203.0.113.7/32", "2001:db8:1::/48"]
    }
    ping = {
      description = "Path MTU and ping"
      direction   = "egress"
      protocol    = "icmp"
      ranges      = ["0.0.0.0/0"]
    }
  }
}

run "starts_closed" {
  assert {
    condition     = mgc_network_security_groups.this.disable_default_rules
    error_message = "The default rules allow all inbound traffic and must be off."
  }
}

run "one_rule_per_range" {
  assert {
    condition     = join(",", sort(keys(mgc_network_security_groups_rules.this))) == "ping/0.0.0.0/0,ssh/2001:db8:1::/48,ssh/203.0.113.7/32,web/0.0.0.0/0"
    error_message = "Each range needs its own rule, with an address that does not depend on the order."
  }
  assert {
    condition     = mgc_network_security_groups_rules.this["ssh/2001:db8:1::/48"].ethertype == "IPv6" && mgc_network_security_groups_rules.this["ssh/203.0.113.7/32"].ethertype == "IPv4"
    error_message = "The family must come from the range."
  }
  assert {
    condition     = mgc_network_security_groups_rules.this["web/0.0.0.0/0"].port_range_min == 443 && mgc_network_security_groups_rules.this["web/0.0.0.0/0"].port_range_max == 443
    error_message = "Without port_to, the rule must cover one port."
  }
  assert {
    condition     = mgc_network_security_groups_rules.this["ping/0.0.0.0/0"].port_range_min == null
    error_message = "icmp has no port."
  }
}

run "rejects_ssh_open_to_the_world" {
  command = plan
  variables {
    rules = { ssh = { description = "x", direction = "ingress", protocol = "tcp", port = 22, ranges = ["0.0.0.0/0"] } }
  }
  expect_failures = [var.rules]
}

run "rejects_ssh_open_to_the_world_by_halves" {
  command = plan
  variables {
    rules = { ssh = { description = "x", direction = "ingress", protocol = "tcp", port = 22, ranges = ["0.0.0.0/1", "128.0.0.0/1"] } }
  }
  expect_failures = [var.rules]
}

run "rejects_ssh_open_to_the_world_by_ipv6" {
  command = plan
  variables {
    rules = { ssh = { description = "x", direction = "ingress", protocol = "tcp", port = 22, ranges = ["::/0"] } }
  }
  expect_failures = [var.rules]
}

run "rejects_a_public_range_of_ports_that_starts_at_80" {
  command = plan
  variables {
    rules = { web = { description = "x", direction = "ingress", protocol = "tcp", port = 80, port_to = 5432, ranges = ["0.0.0.0/0"] } }
  }
  expect_failures = [var.rules]
}

run "rejects_tcp_without_a_port" {
  command = plan
  variables {
    rules = { all = { description = "x", direction = "egress", protocol = "tcp", ranges = ["0.0.0.0/0"] } }
  }
  expect_failures = [var.rules]
}

run "rejects_an_unknown_protocol" {
  command = plan
  variables {
    rules = { all = { description = "x", direction = "egress", protocol = "any", ranges = ["0.0.0.0/0"] } }
  }
  expect_failures = [var.rules]
}

run "rejects_an_unknown_direction" {
  command = plan
  variables {
    rules = { web = { description = "x", direction = "inbound", protocol = "tcp", port = 443, ranges = ["0.0.0.0/0"] } }
  }
  expect_failures = [var.rules]
}

run "rejects_a_backwards_range" {
  command = plan
  variables {
    rules = { web = { description = "x", direction = "egress", protocol = "tcp", port = 443, port_to = 80, ranges = ["0.0.0.0/0"] } }
  }
  expect_failures = [var.rules]
}

run "rejects_a_rule_without_ranges" {
  command = plan
  variables {
    rules = { web = { description = "x", direction = "ingress", protocol = "tcp", port = 443, ranges = [] } }
  }
  expect_failures = [var.rules]
}
