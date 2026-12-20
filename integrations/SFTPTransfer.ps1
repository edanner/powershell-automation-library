# Load WinSCP .NET assembly
Add-Type -Path "C:\IT\WinSCPnet.dll"

# Set up session options
$sessionOptions = New-Object WinSCP.SessionOptions -Property @{
    Protocol = [WinSCP.Protocol]::Sftp
    HostName = "ftp.s4.exacttarget.com"
    UserName = "<sftp-service-account>"
    Password = $env:SFTP_PASSWORD  # set in environment, never hardcode
    SshHostKeyFingerprint = "ssh-dss 1024 h3x/vC7bVCBppV4+nRNF3+jM3BKiXwiUjiOtYOEeeuA="
}

$session = New-Object WinSCP.Session

try
{
    # Connect
    $session.Open($sessionOptions)

    
     # Transfer files
    $remotePath = "\\CONTOSO.com\home\ITS-Software\AWS_Data_Sources\Marketing\*"
    $session.GetFiles("/Export/CONTOSO_*", $remotePath).Check()
    
}
finally
{
    $session.Dispose()
}
