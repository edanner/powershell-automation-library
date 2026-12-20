#UPDATES ALL USERS FROM WORKDAY EXPORT

$Users=Import-Csv C:\Users\285265303\Documents\WordayandOkta.csv | foreach  {
$ext10=$_.WorkdayUsername;Get-ADUser –Identity $_.AD_ID –Server dc01.CONTOSO.com –Properties extensionattribute10 | Set-ADUser -Replace @{extensionattribute10="$ext10"}
Write-Host ""
Add-ADGroupMember -Identity "SG - Okta Workday" -Members $_.AD_ID
Write-Host "Updated Securities for" $_.AD_ID
Write-Host ""
 }
