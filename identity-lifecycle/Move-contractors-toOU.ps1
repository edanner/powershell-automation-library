$contractors=import-csv C:\users\285265303\Desktop\contractors.csv 
$contractors|foreach {Move-ADObject -Identity $_.distinguishedname -Server DC01 -TargetPath "OU=Disabled Accounts,OU=Accounts,DC=CONTOSO,DC=com" }
