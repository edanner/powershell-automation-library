#Script to add user on specific group

Import-Csv "C:\Users\285265303\Desktop\Auditors\Terminate-10.3.2017-ForAudiors.csv" | foreach {

Try {
        Write-Host "Disabling $_" -ForegroundColor Green
        Disable-ADAccount -Identity $_.AD_ID -Confirm:$false
        Set-ADUser -Identity $_.AD_ID -Description "Disabled for AD cleanup 10.3.2017"
    }
    Catch {
        Write-warning "$_"
    }
    Finally {
        Write-Host "Completed running command to $_" -ForegroundColor Cyan
            }
}
