
# Import users from CSV
Import-Csv "C:\Users\285265303\Desktop\import.csv" | ForEach-Object {
 $samAccountName = $_."samAccountName"
# Reset user password.
 
#Set-ADUser -Identity $samAccountName -Replace @{Description = "Sleepy's Wave Nine Store"}
#Set-ADAccountExpiration -identity $samAccountName -DateTime "05/8/2017"
Add-DistributionGroupMember -Identity "DL - Datavail Oracle Contractors" -Member $samAccountName
#Set-ADUser -Identity $samAccountName -replace @{extensionAttribute9="Test Account"}
Write-Host "Update of ExtensionAttribute 8,9 have been udated on: "$samAccountName

}


