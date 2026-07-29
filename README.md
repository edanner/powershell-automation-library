# PowerShell Automation Library

A collection of reusable PowerShell scripts for common IT operations tasks across Active Directory, Microsoft 365, Entra ID, and endpoint management.

## What this repo demonstrates

- Organized, categorized automation scripts
- Consistent naming and parameter conventions
- Modular snippets that can be combined into larger runbooks
- Professional documentation and usage examples

## Repository structure

```
powershell-automation-library/
├── README.md
└── scripts/
    ├── ActiveDirectory/
    │   └── Get-ADUserReport.ps1
    ├── EntraID/
    │   └── Get-EntraIDSignInSummary.ps1
    ├── Microsoft365/
    │   └── Get-M365LicenseUsage.ps1
    └── EndpointManagement/
        └── Get-IntuneDeviceInventory.ps1
```

## Naming conventions

| Element | Convention | Example |
|---------|------------|---------|
| Verb-Noun prefix | Approved PowerShell verbs | `Get-`, `Set-`, `New-`, `Remove-`, `Update-` |
| Domain suffix | Domain in the noun | `ADUserReport`, `M365LicenseUsage` |
| File extension | `.ps1` | `Get-ADUserReport.ps1` |

## Quick start

1. Review the `scripts/` folder for the domain you are targeting.
2. Check the comment-based help inside each script.
3. Authenticate to the relevant service:

   ```powershell
   Connect-MgGraph -Scopes "User.Read.All"
   ```

4. Run the script in a non-production environment first.

## Scripts

| Category | Script | Purpose |
|----------|--------|---------|
| Active Directory | `Get-ADUserReport.ps1` | Exports a report of enabled and disabled AD users with key attributes. |
| Entra ID | `Get-EntraIDSignInSummary.ps1` | Summarizes recent sign-ins and risk events for a tenant. |
| Microsoft 365 | `Get-M365LicenseUsage.ps1` | Reports license assignment and available units by SKU. |
| Endpoint Management | `Get-IntuneDeviceInventory.ps1` | Exports a device inventory from Microsoft Intune. |

## Notes

Each script is self-contained and documented. They are intended for learning, demonstration, and as starting points for production runbooks after appropriate review and error handling.

---

*Built for practical IT operations and project delivery demonstration.*
