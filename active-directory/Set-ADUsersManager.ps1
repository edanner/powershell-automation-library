

function Invoke-SQLCommand {
<#
    .SYNOPSIS
        Execute a SQL query with the passed parameters.
    
    .DESCRIPTION
        Execute a SQL query using .NET framework with passed parameters.  Can authenticate 
        to SQL with Windows or SQL credentials. 
    
    .PARAMETER ServerInstance
        The server and\or instance to connect to (e.g. MySQLServer or MySQLServer\MyInstance).
    
    .PARAMETER Database
        Specify the database to run queries against
    
    .PARAMETER Username
        Specify the username for SQL Authentication.
    
    .PARAMETER Password
        Specify the password for SQL Authentication.
    
    .PARAMETER Query
        Specify the query that will be executed.
    
    .EXAMPLE
        Perform a standard query with Windows Authentication. 
    
        PS C:\> Invoke-SQLCommand -ServerInstance 'MySQLServer' -Database 'MyDatabase' -Query "Select * From MyDatabase"
    
    .EXAMPLE
        Perform a standard query with SQL Authentication.  
    
        PS C:\> Invoke-SQLCommand -ServerInstance 'MySQLServer' -Database 'MyDatabase' -Query "Select * From MyDatabase" -Username "sa" -Password "P@ssw0rd"

     .NOTES
        Additional information about the function.
#>    
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true,
                   Position = 1,
                   HelpMessage = 'The server and\or instance to connect to (e.g. MySQLServer or MySQLServer\MyInstance)')]
        [string]$ServerInstance,
        [Parameter(Mandatory = $true,
                   Position = 2,
                   HelpMessage = 'Specify the database to run queries against')]
        [string]$Database,
        [Parameter(Mandatory = $false,
                   Position = 3,
                   HelpMessage = 'Specify the username for SQL Authentication')]
        [string]$Username,
        [Parameter(Mandatory = $false,
                   Position = 4,
                   HelpMessage = 'Specify the password for SQL Authentication')]
        [string]$Password,
        [Parameter(Mandatory = $true,
                   Position = 5,
                   HelpMessage = 'Specify the query that will be executed')]
        [string]$Query
    )
    begin {
        Write-Verbose -Message ('{0} - Creating connection string from passed parameters..' -f $MyInvocation.MyCommand.Name)
        $connStr = New-Object -TypeName System.Data.SqlClient.SqlConnectionStringBuilder
        $connStr['Data Source'] = $ServerInstance
        $connStr['Initial Catalog'] = $Database
        
        if ($Username) {
            Write-Verbose -Message ('{0} - Building connection string for SQL Authentication...' -f $MyInvocation.MyCommand.Name)
            $connStr['User ID'] = $Username
            $connStr['Password'] = $Password
        }
        else {
            Write-Verbose -Message ('{0} - Building connection string for Windows Authentication...' -f $MyInvocation.MyCommand.Name)
            $connStr['Integrated Security'] = $true
        }
        
        Write-Verbose -Message ('{0} - Connection String: {1}' -f $MyInvocation.MyCommand.Name, $connStr.ConnectionString)
        
    } #begin
    process {
        $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
        $Datatable = New-Object -TypeName System.Data.DataTable
        
        $Connection = New-Object -TypeName System.Data.SQLClient.SQLConnection
        $Connection.ConnectionString = $connStr.ConnectionString
        try {
            Write-Verbose -Message ('{0} - Opening connection to {1} ...' -f $MyInvocation.MyCommand.Name, $ServerInstance)
            $Connection.Open()
            $Command = New-Object -TypeName System.Data.SQLClient.SQLCommand
            $Command.Connection = $Connection
            Write-Verbose -Message ('{0} - Connection established: {1:c}' -f $MyInvocation.MyCommand.Name, $stopwatch.Elapsed)
            try {
                
                $Command.CommandText = $Query
                $Command.CommandTimeout = 0
                Write-Verbose -Message ('{0} - Executing command: {1}' -f $MyInvocation.MyCommand.Name, $Query)
                $Reader = $Command.ExecuteReader()
                Write-Verbose -Message ('{0} - Query execution completed: {1:c}' -f $MyInvocation.MyCommand.Name, $stopwatch.Elapsed)
                $Datatable.Load($Reader)
                Write-Verbose -Message ('{0} - Datatable loaded with {2} row(s): {1:c}' -f $MyInvocation.MyCommand.Name, $stopwatch.Elapsed, $Datatable.Rows.Count)
            }
            catch {
                Throw '{0} - There was an issue executing the command. {1}' -f $MyInvocation.MyCommand.Name, $_.Exception.Message
            } #try execute reader
        }
        catch {
            Throw '{0} - Unable to establish connection to {2}. {1}' -f $MyInvocation.MyCommand.Name, $_.Exception.Message, $ServerInstance
        } #try connection
    } #process
    end {
        Write-Verbose -Message ('{0} - Converting System.Data.DataTable to Powershell Object' -f $MyInvocation.MyCommand.Name)
        $results = $DataTable | Select-Object -Property * -ExcludeProperty RowError, RowState, Table, ItemArray, HasErrors
        $results
        $Connection.Close()
        Write-Verbose -Message ('{0} - Completed SQL operations: {1:c}' -f $MyInvocation.MyCommand.Name, $stopwatch.Elapsed)
        $StopWatch.Stop()
    } #end
} 

#Invoke-SQLCommand


$sqlCmd = @"
    SELECT [AD_ID]
          ,[SuperviserSamAccountName]
    FROM [dbo].[Workday_Employees]
    WHERE Status <> 'T'
    AND AD_ID IS NOT NULL
    AND JobTitle IS NOT NULL
    AND JobTitle <> 'None'
    AND WorkerType = 'Employee'
"@

$sqlParams = @{
    ServerInstance = 'sql01'
    Database       = 'AD_User_Mgmt'
    Query          = $sqlCmd
}

$results = Invoke-SQLCommand @sqlParams
$results | Export-CSV -Path ('{0}\SuperVisorAudit_{1}.csv' -f [Environment]::GetFolderPath('Desktop'), (Get-Date -Format 'MMddyyHmmss'))

$DomainController = 'DC01'

$i = 0
$results = foreach ($record in $results) {

    $i++
    $percentComplete = ($i / $results.Count)
    Write-Progress -activity ('Processing user {0} of {1}' -f $i, $results.Count) -status ('Percent Updated: {0:P0}' -f $percentComplete) -PercentComplete ($percentComplete * 100)

    $samAccountName = $record.'AD_ID'
    $SuperviserSamAccountName = $record.'SuperviserSamAccountName'
    $userTileParams = @{
        SamAccountName   = $samAccountName
        SuperviserSamAccountName = $SuperviserSamAccountName
        DomainController = $DomainController
        Verbose          = $true
    }

    Set-ADUser -Identity $samAccountName -Manager $SuperviserSamAccountName
    Write-Host "User $samaccountname Set to" $SuperviserSamAccountName

  
}
