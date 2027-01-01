# 3. Where the state lives

- Date: 2026-12-31
- Status: proposed, not tested on the platform

## Context

The modules do not choose a backend. Magalu Object Storage speaks the S3 protocol, so the `s3` backend should work, with the AWS checks turned off.

## Decision

Leave the choice to the stack. The starting point for Magalu is:

```hcl
terraform {
  backend "s3" {
    bucket = "<state bucket>"
    key    = "<stack>/terraform.tfstate"
    region = "br-se1"

    endpoints                   = { s3 = "https://br-se1.magaluobjects.com/" }
    skip_region_validation      = true
    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
    use_path_style              = true
  }
}
```

Give the state a bucket and a credential of its own, apart from the backups.

## Consequences

- `use_lockfile` depends on conditional writes, which were not confirmed there. Until they are, only one person may apply at a time.
- The state has no password or key of the machine. It does have addresses and names, so keep it private.
