$list = Get-mailbox -resultsize unlimited
$forwarding = $list | ?{$_.ForwardingSmtpAddress} #not $_.ForwardingAddress as we're not looking for internal
$forwarding | select alias, ForwardingSmtpAddress | ft -AutoSize | out-file C:\users\285265303\desktop\ForwardingRules.txt