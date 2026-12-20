#Specifies Server list to pull from.
$ComputerName = Get-Content "\\CONTOSO.com\home\ITS-Software\Audit\ServerList-IMRON.txt"
#Sets Date/Time Format for exported file.
$Date = Get-Date -Format MM.dd.yyyy.ss
  
#loop through each server in the server list.
foreach ($Computer in $ComputerName) {
    $Results = @()
    ([adsi]"WinNT://$Computer").psbase.Children | ? {$_.SchemaClassName -eq 'Group'} | % {
        foreach ($Member in $($_.psbase.invoke('members'))) {
            $Results += New-Object -TypeName PSCustomObject -Property @{
                name = $Member.GetType().InvokeMember("Name", 'GetProperty', $null, $Member, $null) 
                class = $Member.GetType().InvokeMember("Class", 'GetProperty', $null, $Member, $null) 
                path = $Member.GetType().InvokeMember("ADsPath", 'GetProperty', $null, $Member, $null)
                group = $_.psbase.name
            } 
        }
    }
    #Export results to Auditor's network location.
    $Results | Group-Object Name | Select-Object Name,@{name='Groups';expression={$_.Group | % {$_.Group}}},@{name='Computer';expression={$Computer}} | export-csv "\\CONTOSO.com\home\ITS-Software\Audit\local_admins-IMRON-$date.csv" -NoTypeInformation -Append
}