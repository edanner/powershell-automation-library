Import-Csv "C:\users\285265303\desktop\activateAD.csv" | foreach {

       # Write-Host "Activating $_" -ForegroundColor Green
        Enable-ADAccount -Identity $_.ADID
        Enable-Mailbox -Identity $_.ADID 
        }
