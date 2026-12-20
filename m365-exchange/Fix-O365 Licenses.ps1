$users = import-csv C:\users\285265303\o365fix-titles.csv

$users | foreach {Get-ADUser -Identity $_.adid -Properties * | select samaccountname, title}| export-csv C:\users\285265303\o365fix-titles.csv -NoTypeInformation

#Remove E3 and ADD F1 groups to F1 peoples
$users | foreach {
Add-ADGroupMember -Identity "SG - EMS O365 (F1)" -Members $_.adid -Confirm:$false
Add-ADGroupMember -Identity "SG - EMS O365 (EOP1)" -Members $_.adid -Confirm:$false
Remove-ADGroupMember -Identity "SG - EMS O365 (E3)" -Members $_.adid -Confirm:$false

}

#remove F1 or EOP1 from E3 Users

$users | foreach {
Add-ADGroupMember -Identity "SG - EMS O365 (E3)" -Members $_.samaccountname -Confirm:$false
Remove-ADGroupMember -Identity "SG - EMS O365 (F1)" -Members $_.samaccountname -Confirm:$false
Remove-ADGroupMember -Identity "SG - EMS O365 (EOP1)" -Members $_.samaccountname -Confirm:$false

}

