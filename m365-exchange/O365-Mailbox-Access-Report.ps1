$user = 113675328
Get-Mailbox -ResultSize Unlimited| Get-MailboxPermission | ? {$_.User -match $user -and $_.AccessRights -contains "FullAccess"}