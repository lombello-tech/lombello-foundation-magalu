# 1. A repository of its own

- Date: 2026-12-31
- Status: accepted

## Context

Lombello already has a foundation for AWS: landing zone, accounts, organization policies. Magalu Cloud has none of those pieces, and its provider, credentials and scanners are different.

## Decision

Keep the Magalu modules in a separate repository, with the same layout and the same kind of check. Keep real stacks in the private repository that already holds the others.

## Consequences

- Each CI installs only what it uses, and a Magalu change cannot break the AWS one.
- The scripts that install tools and run checks exist twice. They are short, and can move to a shared place if a third repository appears.
