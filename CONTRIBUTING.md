# Contributing

- Run `scripts/check.sh` before sending a change. It needs no account.
- A new protection needs a test that fails without it.
- Use example values only: `203.0.113.0/24`, `2001:db8::/32`, `example`. No real address, account, bucket or customer name.
- A paid resource must be obvious: no default for what costs money, and its price in the README, with the date.
- Real stacks live in a private repository. Merging here applies nothing.

## Updating the provider

Dependabot does not follow it, because its behaviour is part of what the modules promise.

1. Read the source code of the new version for the items under "What is proven" in the README.
2. Change the version in each `versions.tf`.
3. Write the lock file again, then run the checks:

```sh
cd examples/single-server
terraform init -backend=false -upgrade
terraform providers lock -platform=linux_amd64 -platform=linux_arm64 -platform=darwin_arm64
```
