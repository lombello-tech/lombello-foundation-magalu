# The API key comes from outside: never write it in a file of this repository.
provider "mgc" {
  region  = var.region
  api_key = var.api_key
}

locals {
  anywhere = ["0.0.0.0/0", "::/0"]
}

module "network" {
  source = "../../modules/network"

  name       = var.name
  cidr_block = "172.20.0.0/16"
  subnets = {
    public = {
      cidr_block        = "172.20.0.0/24"
      availability_zone = var.availability_zone
    }
  }
}

# The outer wall. The machine has its own, which also knows which user is talking.
module "firewall" {
  source = "../../modules/firewall"

  name = var.name
  rules = {
    http = {
      description = "Redirect to HTTPS and certificate challenge"
      direction   = "ingress"
      protocol    = "tcp"
      port        = 80
      ranges      = ["0.0.0.0/0"]
    }
    https = {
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
      ranges      = var.operator_ranges
    }
    out-http = {
      description = "System packages"
      direction   = "egress"
      protocol    = "tcp"
      port        = 80
      ranges      = local.anywhere
    }
    out-https = {
      description = "Certificates, packages and backups"
      direction   = "egress"
      protocol    = "tcp"
      port        = 443
      ranges      = local.anywhere
    }
    out-dns = {
      description = "Names"
      direction   = "egress"
      protocol    = "udp"
      port        = 53
      ranges      = local.anywhere
    }
    out-dns-tcp = {
      description = "Names with long answers"
      direction   = "egress"
      protocol    = "tcp"
      port        = 53
      ranges      = local.anywhere
    }
    out-ntp = {
      description = "Clock"
      direction   = "egress"
      protocol    = "udp"
      port        = 123
      ranges      = local.anywhere
    }
  }
}

module "server" {
  source = "../../modules/instance"

  name              = var.name
  vpc_id            = module.network.vpc_id
  subnet_id         = module.network.subnet_ids["public"]
  security_group_id = module.firewall.security_group_id
  ssh_public_key    = var.ssh_public_key
  machine_type      = var.machine_type
  image             = var.image
  availability_zone = var.availability_zone
}

# The copies live outside the machine, so losing it does not lose them.
module "backups" {
  source = "../../modules/backup-bucket"

  name = var.backup_bucket_name
}
