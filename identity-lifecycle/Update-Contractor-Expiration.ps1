$list = import-csv "C:\Users\285265303\Desktop\CSVs\ClearLink Contractors\ClearLink Contractors.csv"
$list | foreach {Set-ADAccountExpiration -Identity $_.AD_ID -Server dc01 -DateTime 01/23/2018
Write-Host $_.AD_ID "expiration date has been extended 90 days 01/23/2018"}