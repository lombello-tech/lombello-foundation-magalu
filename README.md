# Lombello Foundation · Magalu Cloud

Terraform modules for one small server on [Magalu Cloud](https://magalu.cloud), closed by default, with backups outside the machine.

> [!IMPORTANT]
> **Nothing here has been applied.** The checks use a mocked provider. They prove what the code asks for, not what the platform does. See [What is proven](#what-is-proven).

## What you get

Module | What it creates | What it refuses
---|---|---
[network](modules/network) | VPC, address pool and subnets | Public ranges, and subnets outside the pool
[firewall](modules/firewall) | Security group without the default rules, which allow all inbound traffic | SSH or any port other than 80 and 443 open to the world, and rules without a port
[instance](modules/instance) | Machine with its own interface, SSH key and fixed public address | A second security group on the interface, and keys other than Ed25519
[backup-bucket](modules/backup-bucket) | Bucket with versions and lock | Deletion by Terraform

[examples/single-server](examples/single-server) puts the four together. This repository stops at the edge of the machine: hardening the operating system belongs to whoever runs the application.

## Try it

Needs Linux x86-64, Python 3 and Git. No account, no credentials, no cost.

```sh
scripts/install-tools.py
scripts/check.sh
```

Each refusal in the table has a test that fails without it, except `prevent_destroy`, which Terraform does not let a test observe.

## Use it

Call the modules from a stack of your own, in a private repository, pinned to a commit:

```hcl
module "firewall" {
  source = "git::https://github.com/lombello-tech/lombello-foundation-magalu.git//modules/firewall?ref=<commit>"
  # ...
}
```

1. Copy [examples/single-server](examples/single-server) and its lock file.
2. Choose where the state lives: see [ADR 3](docs/adr/0003-state.md).
3. Set the API key in `TF_VAR_api_key`. It is ephemeral, so it stays out of the plan and the state.
4. Read the image and machine names offered to your account with the data sources `mgc_virtual_machine_images` and `mgc_virtual_machine_types`. The names in the example were not checked against a real account.
5. Review the plan. **Applying it creates a machine that is billed.**

## Costs

Public prices with taxes, read for 2 October 2026. Check them again before applying.

Resource | Price
---|---
Machine, 2 vCPUs, 4 GB, 40 GB | R$ 102.99 a month
Object Storage | R$ 0.10 per GiB a month, and R$ 0.10 per GiB out
Public address, traffic out of the machine | Not charged on that date

## What is proven

Claim | How
---|---
The code is valid and keeps its protections | `terraform validate` and `terraform test`, with a mocked provider
The behaviours below | Read in the source code of provider 0.56.0
Anything on the real platform | **Not proven.** No plan or apply ever ran against an account

What the source code of the provider shows, and the modules work around or cannot change:

- A machine created without an interface gets the default security group. That is why the module creates the interface first and reads back which groups are on it, before the machine exists.
- `lock = true` on a bucket asks for a retention of **one day**, and the provider has no setting for more. Someone who steals the bucket key can delete a version once that day is over. Keep a second copy elsewhere, under another credential.
- Changing the image or the zone replaces the machine and its disk. So does changing `name`, because the interface carries it too. `prevent_destroy` refuses all three. Changing the machine type does not replace it.
- A change to a firewall rule replaces the rule, which closes it for a moment.

Not known until the first real use:

- Whether DHCP and IPv6 neighbour discovery work without rules of their own.
- Whether the machine gets a public IPv6 address. Inbound IPv6 is closed either way, unless `operator_ranges` has an IPv6 network.
- Whether the state lock works on Magalu Object Storage.

**No scanner covers this provider.** tflint and trivy have no rules for `mgc`, so a green scan would mean nothing. The validations and the tests are the only net.

## Find your way

- [Decisions](docs/adr)
- [Contributing](CONTRIBUTING.md)

## Resumo em português

Módulos Terraform para um servidor pequeno na Magalu Cloud: rede, firewall, máquina e cópias. O firewall nasce fechado e recusa SSH aberto ao mundo. A máquina só é criada depois de conferir que nenhum outro grupo de segurança está nela. **Nada foi aplicado em conta real.** Os testes rodam sem credencial e sem custo. A trava das cópias dura só um dia, porque o provedor não oferece mais. Mantenha uma segunda cópia fora da Magalu.

## License

[Apache-2.0](LICENSE)
