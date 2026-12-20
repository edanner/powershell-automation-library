
#get all mobile devices in the disabled OU
$MobileDevices = Get-ADObject -SearchBase "OU=Disabled Accounts,OU=Accounts,DC=CONTOSO,DC=com" -Filter {ObjectClass -eq "msExchActiveSyncDevice"} | select ObjectGuid
$MobileDevices | foreach {Remove-ADObject -Identity $_.objectguid -Confirm:$false}

#get all the active sync folders that the devices were in from the disabled OU
$ActiveSyncFolder = Get-ADObject -SearchBase "OU=Disabled Accounts,OU=Accounts,DC=CONTOSO,DC=com" -Filter {ObjectClass -eq "msExchActiveSyncDevices"} | select Distinguishedname
$ActiveSyncFolder | foreach {Remove-ADObject -Identity $_.distinguishedname -Confirm:$false}


$90Days = (Get-Date).AddDays(-90)
Get-ADUser -Filter {LastLogonDate -lt $90Days} -SearchBase "OU=Disabled Accounts,OU=Accounts,DC=CONTOSO,DC=com" | Remove-Adobject -Confirm:$false
