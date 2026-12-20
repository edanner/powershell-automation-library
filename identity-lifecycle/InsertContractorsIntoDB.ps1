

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
} #Invoke-SQLCommand



#Invoke-sqlcmd Connection string parameters
$params = @{'server'='sql01';'Database'='sql01'}


#Prepare Insert Statement
$insert = @'
	INSERT INTO [AndyDBTEST].[dbo].[Andy_DB_Table](Name,SamAccountName,DisplayName,AccountExpirationDate,ManagerEmail,ManagerSamAccountName)
	VALUES ('{0}','{1}','{2}','{3}','{4}','{5}')
'@
 
 
Try {
    #Define connction string of target database
	$connectionString = 'Data Source=sql01;Initial Catalog=AndyDBTEST;Integrated Security=SSPI'
    # connection object initialization
	$conn = New-Object System.Data.SqlClient.SqlConnection($connectionString)
    #Open the Connection 
	$conn.Open()
    # Prepare the SQL 
	$cmd = $conn.CreateCommand()
    $cmd.CommandText = "TRUNCATE TABLE [AndyDBTEST].[dbo].[Andy_DB_Table]"
    $cmd.ExecuteNonQuery()
    #Script ouput transformation to SQL table
	Get-ADUser -Filter * -SearchBase "OU=Accounts,DC=CONTOSO,DC=com" -Server dc01 -Properties name,samaccountname,displayname,accountexpirationdate,accountexpires,manager | where {($_.enabled -eq $true) -and ($_.accountexpires -ne "0") -and ($_.accountexpires -ne "9223372036854775807")} |`
    Select name,samaccountname,displayname,accountexpirationdate, @{N="ManagerEmail";E={(get-aduser $_.manager -Properties emailaddress).emailaddress}}, @{N="ManagerSamAccountName";E={(get-aduser $_.manager -Properties Samaccountname).Samaccountname}} |`
		ForEach-Object{
			$cmd.CommandText = $insert -f $_.Name, $_.SamAccountName, $_.DisplayName, $_.AccountExpirationDate,  $_.ManagerEmail, $_.ManagerSamAccountName
			$cmd.ExecuteNonQuery()
	}
    #Close the connection
	$conn.Close()
}
Catch {
	Throw $_
}
 

$CurrentDate   = Get-Date -Format MM-dd-yyyy
$file = "C:\users\285265303\Desktop\Contractor-Test\Contractor$CurrentDate.Html"
$Style = @"
<style>
    BODY{font-family:Calibri;font-size:12pt; text-align:center; vertical-align:middle;}
        TABLE{border-width: 1px;border-style: solid;border-color: black;border-collapse: collapse; padding-right:5px}
        TH{border-width: 1px;padding: 5px;border-style: solid;border-color: black;color:black;background-color:#ff4000 }
        TH{border-width: 1px;padding: 5px;border-style: solid;border-color: black;background-color:White}
        TD{border-width: 1px;padding: 5px;border-style: solid;border-color: black;background-color:White}
</style>
"@


#Get all the managers e-mail addresses.

 $sqlCmd = @"
  Select * 
  FROM [AndyDBTEST].[dbo].[Andy_DB_Table]
  WHERE
  AccountExpirationDate between GETDATE() and DATEADD (DAY,7, GETDATE ())
"@

$results = Invoke-SQLCommand -ServerInstance 'sql01' -Database 'AndyDBTEST' -Query $sqlCmd
$managerstoEmail = $results | select  manageremail -Unique


#begin e-mailing managers the list of contractors.

Foreach  ($manager in $managerstoEmail){ 
$managers     =$manager.ManagerEmail
write-host "$managers"

$sqlCmd = @"
  Select * 
  FROM [AndyDBTEST].[dbo].[Andy_DB_Table]
  WHERE ManagerEmail = '$managers'
  AND
  AccountExpirationDate between GETDATE() and DATEADD (DAY,7, GETDATE ())
"@
$Email = "Please find attached a list of you Contractors that are expiring in 7 Days"
Invoke-SQLCommand -ServerInstance 'sql01' -Database 'AndyDBTEST' -Query $sqlCmd | ConvertTo-Html -body ""-Head $style  |Out-File $file
$READHTML = [System.IO.File]::ReadAllText($file)

$body= @"
<style>
.colorchange {{color:#4F81BD;}}
ind {{text-indent:50px;}} 
</style>
<html xmlns="http://www.w3.org/1999/xhtml">
<body>
<div style="background-color:#ff4000; color:white; padding:20px;">
<p style="font-family:Tahoma, Geneva, sans-serif; font-size:15pt"; align=center><b>The following CONTOSO Contractor account(s) will expire within 7 days</b></p>
</p>
</div>
</body>
</html>
"@

$Body += $READHTML


#send the e-mail
$mailParams= @{
    From        ="Service.Desk@CONTOSO.com"
    To          = "Andy.Martinez@CONTOSO.com"
    SmtpServer  = "relay.CONTOSO.com"
    Subject     = "$Managers's Expiring Contractor list"
    BodyAsHtml  = $True
    Body        = $Body
    Priority    = "HIGH"   
}

#Send-MailMessage @mailparams


}

