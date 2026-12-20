$report = @()
$VMs = Get-datastore | Where {$_.name -like 'aus1-ad1-xen1-load-testing02'} | Get-VM
Foreach ($VM in $VMs){
    $line = $VM | Select Name,
    @{N="Network";E={$_.Networkadapters.NetworkName}}
    $report += $line
    }
    $report | Export-csv C:\users\285265303\Desktop\VDIlist.csv -NoTypeInformation -UseCulture

