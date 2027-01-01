# 2. The interface and its firewall exist before the machine

- Date: 2026-12-31
- Status: proposed

## Context

A machine created without an interface joins the default security group, which allows all inbound traffic. Rules from every group add up, so attaching a strict group later does not close anything.

The machine accepts a list of groups at creation, but the provider does not show afterwards which ones are really attached.

## Decision

The module creates the interface, attaches one security group, reads the interface back and only then creates the machine. The read has a postcondition: exactly one group, ours. The public address is attached last.

## Consequences

- A plan fails when someone attaches another group in the panel. That is on purpose.
- The platform must return the groups on the first read. If it answers late, the first apply stops before creating the machine, and running it again is enough.
