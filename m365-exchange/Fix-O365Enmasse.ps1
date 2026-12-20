$USERS=Import-Csv C:\users\285265303\Desktop\FIXO365.csv

$USERS | foreach { 
#disable existing corrupted mailbox 
Disable-RemoteMailbox -Identity $_.UserPrincipalName -Confirm:$false
#or disable existing corrupted remote mailbox 
Disable-Mailbox -Identity $_.UserPrincipalName -Confirm:$false


}



$USERS | foreach {

Enable-MailUser $_.UserPrincipalName -ExternalEmailAddress $_.mail
}

$csvcount = $users.count
$i=0
$Users | foreach {
$i++
Write-Progress -Activity "Doing Stuff" -Status "$i out of $csvcount" -PercentComplete (($i / $csvcount) * 100)

Set-ADUser $_.UserPrincipalName –Replace @{msExchRecipientDisplayType = “-2147483642”}
Set-ADUser $_.UserPrincipalName –Replace @{msExchRecipientTypeDetails = “2147483648”}
Set-ADUser $_.UserPrincipalName –Replace @{msExchRemoteRecipientType = “4”}
}


$csvcount = $users.count
$i=0
$USERS | foreach {
$i++
Write-Progress -Activity "Doing Stuff" -Status "$i out of $csvcount" -PercentComplete (($i / $csvcount) * 100)
Set-RemoteMailbox $_.UserPrincipalName –RemoteRoutingAddress “SMTP:$($_.UserPrincipalName)@Contoso Retail.mail.onmicrosoft.com” -Confirm:$false
}

#adapt script for all users
