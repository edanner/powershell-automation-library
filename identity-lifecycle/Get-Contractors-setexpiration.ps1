$Export_Path = "C:\Users\285265303\desktop\contractors.csv"

$contractors = get-aduser -Filter * -Server dc01 -Properties enabled,
accountexpirationdate,
name,
samaccountname,
extensionattribute8,
extensionattribute9,
distinguishedname | where {$_.extensionattribute8 -Like "Contract*" -and $_.extensionattribute9 -like "Contract*" -and $_.distinguishedname -notlike "*Disable*"} | select enabled,
accountexpirationdate,
name,
@{N="ADID";E={$_.samaccountname}},
extensionattribute8,
extensionattribute9,
distinguishedname

$contractors.Count
$contractors | export-csv $Export_Path -NoTypeInformation

$list = import-csv $Export_Path
$list | foreach {Set-ADAccountExpiration -Identity $_.ADID -Server dc01 -DateTime 5/20/2017}
