# Load WinSCP .NET assembly
Add-Type -Path "C:\IT\WinSCPnet.dll"

# Set up session options
$sessionOptions = New-Object WinSCP.SessionOptions -Property @{
    Protocol = [WinSCP.Protocol]::Sftp
    HostName = "203.0.113.10"
    PortNumber = 10022
    UserName = "<sftp-service-account>"
    Password = $env:SFTP_PASSWORD  # set in environment, never hardcode
    SshHostKeyFingerprint = "ecdsa-sha2-nistp256 256 7fE36HF5JrmFRW7TqQ1Q3cgeDcnm62mo91bhRV8fh0s="
}

$session = New-Object WinSCP.Session

try
{
    # Connect
    $session.Open($sessionOptions)

    
    # Transfer files
    $remotePath = "\\CONTOSO.com\corp\IT_Software\temp\*"
    $session.GetFiles("/srv/sftp/<sftp-service-account>/INT_Turnover/Employee_Turnover_Report_For_Tableau_Integration*", $remotePath).Check()

 
   $session.PutFiles("$remotePath", "/srv/sftp/<sftp-service-account>/INT_Turnover_Prod/*").Check()
    

}
finally
{
    $session.Dispose()
}

