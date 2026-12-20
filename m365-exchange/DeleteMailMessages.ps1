Get-Mailbox -ResultSize unlimited | Search-mailbox -SearchQuery 'Subject:"Fw: ACTION REQUIRED | Organizational Information on Contoso Retail Employee Status"' -DeleteContent |Export-Csv 'C:\users\285265303\Desktop\CSVs\Force Password Reset\E-mailAudit.csv'

