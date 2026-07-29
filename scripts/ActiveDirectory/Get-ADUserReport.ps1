<#
.SYNOPSIS
    Exports a report of Active Directory users with key attributes.
.DESCRIPTION
    Demonstrates querying AD users and exporting a structured report.
    This is a portfolio demonstration script — validate in a lab before production use.
.PARAMETER SearchBase
    Distinguished name of the OU to search.
.PARAMETER OutputPath
    Path for the CSV output.
.EXAMPLE
    .\Get-ADUserReport.ps1 -SearchBase "OU=Users,DC=contoso,DC=com" -OutputPath C:\temp\ad-users.csv
#>
[CmdletBinding()]
param (
    [Parameter(Mandatory=$true)]
    [string]$SearchBase,

    [Parameter(Mandatory=$true)]
    [string]$OutputPath
)

Import-Module ActiveDirectory

$properties = @(
    "Name",
    "UserPrincipalName",
    "Enabled",
    "Department",
    "Title",
    "LastLogonDate",
    "PasswordLastSet",
    "AccountExpirationDate"
)

Get-ADUser -Filter * -SearchBase $SearchBase -Properties $properties |
    Select-Object $properties |
    Export-Csv -Path $OutputPath -NoTypeInformation

Write-Host "AD user report saved to $OutputPath" -ForegroundColor Cyan
