# Load WinSCP .NET assembly
Add-Type -Path "C:\IT\WinSCPnet.dll"

# Set up session options
$sessionOptions = New-Object WinSCP.SessionOptions -Property @{
    Protocol = [WinSCP.Protocol]::Sftp
    HostName = "transfer.CONTOSO.com"
    UserName = "<sftp-service-account>"
    Password = $env:SFTP_PASSWORD  # set in environment, never hardcode
    SshHostKeyFingerprint = "ssh-ed25519 255 R6DuSBKL6WmfEFWAhD7S7Y7BUgi4Q/fLOP58Qslh62w="
}

$session = New-Object WinSCP.Session

try
{
    # Connect
    $session.Open($sessionOptions)

    
     # Transfer files
    $uploadfile = "\\CONTOSO.com\home\ITS-Software\Identity Managment\Workday INT\IDM_FullFile_Workday.csv"
    $downloadfile = "\\CONTOSO.com\home\ITS-Software\Identity Managment\Workday INT\*"
      
    $session.PutFiles("$uploadfile", "/oneid/Prod/INT0043/").Check()
    $session.GetFiles("/oneid/Prod/INT0021/*", $downloadfile).Check()
    
    
}
finally
{
    $session.Dispose()
}

