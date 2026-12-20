# IT Automation — PowerShell & SQL Portfolio

Production automation scripts written and operated in enterprise IT environments
(retail enterprise, ~1,000+ store locations, multi-thousand-user directory).
Focus areas: **identity lifecycle automation, Active Directory, Microsoft 365 /
Exchange Online administration, HRIS-driven provisioning, and bulk migrations.**

All company-specific names, hosts, and credentials have been sanitized —
variables are shown as placeholders or environment variables. These are
sanitized copies of real operational tooling, kept as evidence of work performed.

## Layout

| Folder | Domain | Highlights |
|---|---|---|
| `identity-lifecycle/` | HRIS → AD provisioning | Workday↔AD SFTP sync, employee-ID write-back, contractor lifecycle & expiration automation, OU staging moves |
| `active-directory/` | AD operations at scale | Bulk account create/disable/activate, manager-attribute repair, group-diff auditing, stale-account cleanup (90-day + ActiveSync removal) |
| `m365-exchange/` | M365 / Exchange Online | License remediation en-masse (F3/E5), mailbox access & auditing reports, mailbox migration, forwarding governance |
| `migrations/` | Bulk data moves | Multi-threaded ShareFile delta sync, mailbox-folder merge |
| `infrastructure/` | Server/VMware ops | VM reports, port-group audits, server/group inventory |
| `integrations/` | Third-party sync | Ataata (security-awareness platform) user sync — iterated through 6 production versions; HRIS SFTP automation |
| `sql/` | Reporting queries | MDM/store-ops validation queries, Workday ops-hierarchy view, license-count queries |

## Patterns worth noting

- **HR-driven identity lifecycle**: HRIS exports (Workday) consumed over SFTP,
  transformed to CSV, and applied to AD — account state follows HR truth.
- **Bulk operations done safely**: CSV-pipeline inputs, `-WhatIf`-friendly
  structure, per-object error handling, and report-back exports.
- **Iteration in production**: the Ataata sync went through six versions —
  real tooling maintained, not a one-shot script.

## Environment notes

- Scripts target Windows Server AD, Exchange Online / M365 (MSOnline, AzureAD,
  ExchangeOnlineManagement modules), VMware PowerCLI, and WinSCP .NET for SFTP.
- Secrets are never hardcoded — SFTP credentials are read from
  `$env:SFTP_PASSWORD` (set in the service account's environment).
