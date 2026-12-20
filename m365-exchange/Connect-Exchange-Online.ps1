
$CreateEXOPSSession = (Get-ChildItem -Path $env:userprofile -Filter CreateExoPSSession.ps1 -Recurse -ErrorAction SilentlyContinue -Force | Select -Last 1).DirectoryName
. "$CreateEXOPSSession\CreateExoPSSession.ps1"


Connect-EXOPSSession -UserPrincipalName 285265303@CONTOSO.com


#get-adgroup -Filter {name -like "SG - Title*"} | select name | export-csv C:\users\285265303\Desktop\Titles.csv -NoTypeInformation



#$Search=New-ComplianceSearch -Name "Gleike Mistake" -ExchangeLocation All -ContentMatchQuery '(Received:6/07/2021..6/07/2021) AND (Subject:"All In Meeting Notes")'
#Start-ComplianceSearch -Identity $Search.Identity