Function Get-VMReport{

 <#
   .Synopsis
            Get-VMReport is a function that will provide a report on a VM or groups of VMs

   .Parameter - VM
            This parameter is for the VM(s) which you would like a report of.
   
   .Parameter - Path
            This parameter is for the path which you would like your report to be exported to. This parameter is set to a value unless specified in the command.
   
   .Example #1 -  this will provide a report for all vms that have r3 in their name

            PS C:\Scripts> Get-VMReport -VM ((get-vm *r3* | select name) -replace "@{name=","" -replace "}","")
   
   .Example #2 - this will provide a report for the vm named sql01

            PS C:\Scripts> Get-VMReport -VM sql01

   .Example #3 - This will provide a report for the VM specified in the variable

            PS C:\Scripts> $VM = "sql01"
            PS C:\Scripts> Get-VMReport -VM $VM
                        
   .Notes
    NAME: Get-VMReport
    AUTHOR: Tiger Team: Luis Dunn & Michael Swann
    LASTEDIT: 4/10/2016
    #>
       [CmdletBinding()]
param (
       [Parameter(Mandatory,
                  ValueFromPipeline,
                  ValueFromPipelineByPropertyName)]
       [string[]]$VM,

       [ValidateNotNullOrEmpty()]
       [string]$Path = "C:\users\198324772\desktop\VM_Report_$Date.csv"
)



#### VM Report Variables ####

Write-Host "Setting VM Variables"

$Date = ((get-date -Format d) -replace "/",".")
$VMS = Get-VM $VM

Write-Host "Building report for VM(S)"

#### VM Report ####

$VMS | select name,
        @{N="Host Name";E={$_.extensiondata.guest.hostname}},
        @{N="IP Address";E={$_.extensiondata.guest.ipaddress}},
        @{N="Domain Name";E={($_.ExtensionData.Guest.HostName -split '\.')[1,2] -join '.'}},
        @{N="Virtual Sockets";E={$_.ExtensionData.Config.Hardware.NumCPU/$_.ExtensionData.Config.Hardware.NumCoresPerSocket}},
        @{N="Cores per Socket";E={$_.ExtensionData.Config.Hardware.NumCoresPerSocket}},
        @{N="Total Number of Cores";E={$_.ExtensionData.Config.Hardware.NumCPU}},
        @{N="RAM(GB)";E={$_.MemoryGB}},
        @{N="VM Host";E={$_ | get-vmhost}},
        @{N="Cluster";E={$_ | Get-Cluster}},
        @{N="Datacenter";E={$_ | Get-Datacenter}},
        @{N="Datastore";E={$_ | Get-Datastore}},
        @{N="Mac Address";E={($_ | Get-NetworkAdapter).MacAddress -join ", "}},
        @{N="VMTools Status";E={$_.ExtensionData.Guest.ToolsStatus}},
        @{N="VMTools Version Status"; E={$_.ExtensionData.Guest.ToolsVersionStatus}},
        @{N="VMTools Running Status";E={$_.ExtensionData.Guest.ToolsRunningStatus}},
        @{N="PortGroup";E={$_.NetworkAdapters.networkname}},
        @{N="VM Tag(s)";E={($_ | Get-TagAssignment | select tag) -replace "VM Tags/","" -replace "@{tag=","" -replace "}","" -join ", "}},
        @{N="Hard_Disk_1_Provisioned(GB)";E={($_.harddisks | where name -eq "hard disk 1" | select capacitygb) -replace "@{capacitygb=","" -replace "}",""}},
        @{N="Hard_Disk_2_Provisioned(GB)";E={($_.harddisks | where name -eq "hard disk 2" | select capacitygb) -replace "@{capacitygb=","" -replace "}",""}},
        @{N="Hard_Disk_3_Provisioned(GB)";E={($_.harddisks | where name -eq "hard disk 3" | select capacitygb) -replace "@{capacitygb=","" -replace "}",""}},
        @{N="Cpu Usage Average";E={[Math]::Round((($_ |Get-Stat -Stat cpu.usage.average -Start (Get-Date).AddHours(-720)-IntervalMins 5 -MaxSamples (8640) |Measure-Object Value -Average).Average),2)}},
        @{N="Mem.Usage.Average";E={[Math]::Round((($_ |Get-Stat -Stat mem.usage.average -Start (Get-Date).AddHours(-720)-IntervalMins 5 -MaxSamples (8640) |Measure-Object Value -Average).Average),2)}},
        @{N="PowerState";E={$_.PowerState}} | 
        sort name | 
        Export-Csv $Path -NoTypeInformation
        
Write-Host "VM Report has been completed and can be found at $Path"


}