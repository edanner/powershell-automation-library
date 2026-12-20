Search-Mailbox -Identity "535611986" -TargetMailbox "183265974" -TargetFolder "OLD ACCOUNT (535611986)"  -LogLevel Full

Disable-Mailbox 535611986

Get-Mailbox 183265974 | Set-Mailbox -PrimarySmtpAddress "Alyaa.Qasim@CONTOSO.com" -EmailAddressPolicyEnabled:$False