#UPDATES ALL USERS FROM WORKDAY EXPORT

$Users=Import-Csv C:\Users\285265303\Documents\UpdateALL.csv | foreach  {
$ext10=$_.WorkdayUsername;Get-ADUser –Identity $_.AD_ID –Server dc01.CONTOSO.com –Properties extensionattribute10 | Set-ADUser -Replace @{extensionattribute10="$ext10"}
Set-ADUser -Identity $_.AD_ID -Title $_.JobTitle -Manager $_.SuperviserSamAccountName 
Write-Host "Updated" $_.AD_ID "with Job Title"  $_.JobTitle "and Updated Manager to " $_.SuperviserSamAccountName
Write-Host ""

#Add-ADGroupMember -Identity $_.DLTitle -Members $_.AD_ID
Add-ADGroupMember -Identity $_.SGTitle -Members $_.AD_ID
#Add-ADGroupMember -Identity $_.SGMarket -Members $_.AD_ID
#Write-Host "Updated Securities for" $_.AD_ID "with "$_.DLTitle ", " $_.SGTitle ", " $_.SGMarket
Write-Host ""
 }
