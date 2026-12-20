$Contractors = Get-ADUser -Filter * -SearchBase "OU=Contractors,OU=RES Managed Accounts,OU=Accounts,DC=CONTOSO,DC=com" -Properties *  |  select Name, Manager, accountExpires, enabled

 

$Output = foreach($C in $Contractors){

 $manager = $null


$Manager = Get-ADuser -F "distinguishedname -eq '$($C.manager)'"

 $lngValue = $C.accountExpires
    if(($lngValue -eq 0) -or ($lngValue -gt [DateTime]::MaxValue.Ticks)) {
        $AcctExpires = "<Never>"
    } else {
        $Date = [DateTime]$lngValue
        $AcctExpires = $Date.AddYears(1600).ToLocalTime()
        }


    
  New-Object -TypeName PSObject -Property @{
        Manager = $Manager.name
        Contractor = $C.name
        ContractorExpiration = $AcctExpires
        ContractorEnabled  = $C.Enabled
  }
  } $Output | Export-csv "C:\users\285265303\Desktop\ContractorsClean2.csv" -NoTypeInformation -Append