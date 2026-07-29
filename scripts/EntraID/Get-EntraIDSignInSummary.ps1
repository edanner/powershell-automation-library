<#
.SYNOPSIS
    Summarizes recent Entra ID sign-ins and risk events.
.DESCRIPTION
    Demonstrates querying sign-in logs via Microsoft Graph.
    This is a portfolio demonstration script — validate in a lab before production use.
.PARAMETER Days
    Number of days to look back. Default is 7.
.PARAMETER OutputPath
    Optional CSV output path.
.EXAMPLE
    .\Get-EntraIDSignInSummary.ps1 -Days 7 -OutputPath C:\temp\signins.csv
#>
[CmdletBinding()]
param (
    [int]$Days = 7,
    [string]$OutputPath
)

Import-Module Microsoft.Graph.Reports

Connect-MgGraph -Scopes "AuditLog.Read.All"

$startTime = (Get-Date).AddDays(-$Days).ToString("yyyy-MM-ddTHH:mm:ssZ")
$endTime   = (Get-Date).ToString("yyyy-MM-ddTHH:mm:ssZ")

$signIns = Get-MgAuditLogSignIn -Filter "createdDateTime ge $startTime and createdDateTime le $endTime" -All | Select-Object @{
    Name = "User";              Expression = { $_.UserPrincipalName }
}, @{
    Name = "App";               Expression = { $_.AppDisplayName }
}, @{
    Name = "Status";            Expression = { $_.Status.ErrorCode }
}, @{
    Name = "Location";          Expression = { $_.Location.City + ", " + $_.Location.CountryOrRegion }
}, @{
    Name = "RiskLevel";         Expression = { $_.RiskLevelDuringSignIn }
}, @{
    Name = "CreatedDateTime";   Expression = { $_.CreatedDateTime }
}, @{
    Name = "ClientApp";         Expression = { $_.ClientAppUsed }
}

$signIns | Format-Table -AutoSize

if ($OutputPath) {
    $signIns | Export-Csv -Path $OutputPath -NoTypeInformation
    Write-Host "Sign-in summary saved to $OutputPath" -ForegroundColor Cyan
}
