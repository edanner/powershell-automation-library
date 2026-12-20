

#### Set Variable ####

Write-Host "
Importing csv to set script variables"

$Path = import-csv "C:\Users\285265303\Desktop\Master.csv"

#### Create AD User ####

write-host "
Creating AD user accounts"
$Path | foreach {New-ADUser -Enabled $False -GivenName $_.First -Initials $_.Mi -Surname $_.Last -Name $_.Name -DisplayName $_.Display_Name -Description $_.Description -SamAccountName $_.ADID -UserPrincipalName $_.ADID -Title $_.Title -Manager $_.Manager -Department $_.Department -Company $_.Company  -PasswordNotRequired $false -PasswordNeverExpires $false -Path "OU=Test Accounts,OU=RES Managed Accounts,OU=Accounts,DC=CONTOSO,DC=com" -Server dc01}

#### Pause ####

Write-Host "
Five second pause to wait for account creation to complete"
Start-Sleep -Seconds 5

#### Set UPN ###

Write-Host "
Setting UPN for user account"
$Path | foreach {Set-ADUser -Identity $_.ADID -UserPrincipalName ((“{0}@{1}” -f $_.ADID,"CONTOSO.com”)) -Server dc01}

#### Update extensionattribute8 ####

Write-Host "
Updating extensionattribute9"

$Path | foreach {$ext9=$_.extensionattribute9;Get-ADUser –Identity $_.ADID –Server dc01.CONTOSO.com –Properties extensionattribute9 | Set-ADUser -Replace @{extensionattribute9="$ext9"}}

#### Update extenstionattribute9 ####

Write-Host "
Updating extensionattribute8"
$Path | foreach {$ext8=$_.extensionattribute8;Get-ADUser –Identity $_.ADID –Server dc01.CONTOSO.com –Properties extensionattribute8 | Set-ADUser -Replace @{extensionattribute8="$ext8"}}

#### Set Password ####

Write-Host "
Setting user account passwords"
$PW = (Read-Host -Prompt "Provide New Password" -AsSecureString)
$Path | foreach {Set-ADAccountPassword -Identity $_.ADID -NewPassword $PW -Reset -Server dc01}

#### Enable AD Account ####

Write-Host "
Enabling AD user accounts"
$Path | foreach {Get-ADUser -Identity $_.ADID -Server dc01 | Set-ADUser -Enabled $true}