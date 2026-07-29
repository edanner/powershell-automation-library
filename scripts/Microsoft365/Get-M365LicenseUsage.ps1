<#
.SYNOPSIS
    Reports Microsoft 365 license assignment and availability by SKU.
.DESCRIPTION
    Demonstrates reading subscribed SKUs and assigned units via Microsoft Graph.
    This is a portfolio demonstration script — validate in a lab before production use.
.PARAMETER OutputPath
    Optional CSV output path.
.EXAMPLE
    .\Get-M365LicenseUsage.ps1 -OutputPath C:\temp\m365-licenses.csv
#>
[CmdletBinding()]
param (
    [string]$OutputPath
)

Import-Module Microsoft.Graph.Users

Connect-MgGraph -Scopes "Organization.Read.All"

$skus = Get-MgSubscribedSku | Select-Object @{
    Name = "SkuPartNumber";       Expression = { $_.SkuPartNumber }
}, @{
    Name = "PrepaidUnits";        Expression = { $_.PrepaidUnits.Enabled }
}, @{
    Name = "ConsumedUnits";       Expression = { $_.ConsumedUnits }
}, @{
    Name = "AvailableUnits";      Expression = { $_.PrepaidUnits.Enabled - $_.ConsumedUnits }
}

$skus | Format-Table -AutoSize

if ($OutputPath) {
    $skus | Export-Csv -Path $OutputPath -NoTypeInformation
    Write-Host "License report saved to $OutputPath" -ForegroundColor Cyan
}
