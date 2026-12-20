$list = Get-mailbox -resultsize unlimited
$forwarding = $list | ?{$_.ForwardingSmtpAddress} #not $_.ForwardingAddress as we're not looking for internal
$forwarding | select alias, ForwardingSmtpAddress | ft -AutoSize | out-file C:\users\285265303\desktop\ForwardingRules.txt

Get-Mailbox -ResultSize unlimited |select samaccountname, display, PrimarySmtpAddress |export-csv C:\users\285265303\desktop\Non-MigratedMailboxes.csv
Get-User -RecipientTypeDetails UserMailbox -ResultSize Unlimited | where {$_.UseraccountControl -notlike “*accountdisabled*”} | Select samaccountName, name, WindowsEmailAddress |export-csv C:\users\285265303\desktop\Non-MigratedUsers.csv -NoTypeInformation