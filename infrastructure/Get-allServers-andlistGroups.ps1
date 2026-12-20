$ComputerName = Get-Content "\\CONTOSO.com\home\ITS-Software\Audit\Computers.txt"
  # $ComputerName = 'papgenapp01','sql01'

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
    
    $Results | Group-Object Name | Select-Object Name,@{name='Groups';expression={$_.Group | % {$_.Group}}},@{name='Computer';expression={$Computer}} #| export-csv 'C:\users\285265303\Desktop\local_admins.csv' -NoTypeInformation
}