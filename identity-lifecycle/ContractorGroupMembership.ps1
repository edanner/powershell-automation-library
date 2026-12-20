
foreach ($group in (Get-ADGroup -Filter {Name -like 'sg_xen*'}) ){ Get-ADGroupMember -Identity $group | Select name, SamAccountName, @{n='Group';e={$group.Name}} } 


$results = foreach ($group in $(Get-ADGroup -Filter {Name -like 'sg_xen*'}) ){
   Get-ADGroupMember -Identity $group |
   Select name,SamAccountName,
          @{n='Group';e={$group.Name}},
          @{n='IsDangContractor';e={$_.distinguishedName -like '*Contractor*'}}

}
$results| Export-Csv C:\users\285265303\Desktop\XenGroups.csv -NoTypeInformation