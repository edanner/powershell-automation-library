<#
.SYNOPSIS
    Exports a Microsoft Intune device inventory.
.DESCRIPTION
    Demonstrates querying managed devices and exporting a clean inventory report.
    This is a portfolio demonstration script — validate in a lab before production use.
.PARAMETER OutputPath
    Path for the CSV output.
.EXAMPLE
    .\Get-IntuneDeviceInventory.ps1 -OutputPath C:\temp\intune-inventory.csv
#>
[CmdletBinding()]
param (
    [Parameter(Mandatory=$true)]
    [string]$OutputPath
)

Import-Module Microsoft.Graph.DeviceManagement

Connect-MgGraph -Scopes "DeviceManagementManagedDevices.Read.All"

$inventory = Get-MgDeviceManagementManagedDevice -All | Select-Object @{
    Name = "DeviceName";        Expression = { $_.DeviceName }
}, @{
    Name = "UserPrincipalName"; Expression = { $_.UserPrincipalName }
}, @{
    Name = "OS";                Expression = { $_.OperatingSystem }
}, @{
    Name = "OSVersion";         Expression = { $_.OsVersion }
}, @{
    Name = "ComplianceState";   Expression = { $_.ComplianceState }
}, @{
    Name = "LastSync";          Expression = { $_.LastSyncDateTime }
}, @{
    Name = "Manufacturer";      Expression = { $_.Manufacturer }
}, @{
    Name = "Model";             Expression = { $_.Model }
}, @{
    Name = "SerialNumber";      Expression = { $_.SerialNumber }
}

$inventory | Export-Csv -Path $OutputPath -NoTypeInformation
Write-Host "Exported $(($inventory | Measure-Object).Count) Intune devices to $OutputPath" -ForegroundColor Cyan
