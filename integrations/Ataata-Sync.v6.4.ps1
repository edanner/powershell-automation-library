[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

#Key from Ataata Admin Site
   $Key = "5a0ba85e411d0000"
   $Secret = “vFzD9f*5X*”
#Create initial authentication JSON
$Authjson = @"
{
  "key": "$key",
  "secret": "$secret"
}
"@

#URI for initial Authentication
$AuthUri = "https://secure.ataata.com/api/core/clientauthenticate"
#Get members of user groups to add. Replace this with whatever method you use to find AD users (Get-ADUser -SearchBase, for example)
#Add additional properties to the list if you need the EmployeeID field.
#Note: Update will fail on AD account with blank fields that you selected.
#$ADGroup = "Interact Intranet Users"

#URI for User account creation
$UserURI = "https://secure.ataata.com/clientapi/v0/company/user"
#Authenticate and acquire token
$AuthToken = Invoke-RestMethod $AuthUri -ContentType 'application/json' -Method Post -Body $Authjson
 
#Set token variable to pass through header
$Token = $AuthToken.token
#Set User account creation header
$UserHeader = @{ "Authorization" = "Bearer $token"}
 
#Collect list of existing users already present in Ataata.
Write-Host "Loading users in Ataata"
$InAtaata = Invoke-RestMethod -Uri 'https://secure.ataata.com/clientapi/v0/company/users' -Headers $userheader -Method GET -ContentType 'application/json'
#Force serialization
[void][System.Reflection.Assembly]::LoadWithPartialName("System.Web.Extensions")
$jsonserial= New-Object -TypeName System.Web.Script.Serialization.JavaScriptSerializer
$jsonserial.MaxJsonLength  = 67108864
$userHashTable = $jsonserial.DeserializeObject($InAtaata)
#Convert from hash to PSObject
$servicepoint = [Net.ServicePointManager]::FindServicePoint($AuthUri)
$servicepoint.MaxIdleTime = 100000000

Write-Host "Reading users from AD"
$Users =  Get-ADUser -SearchBase "OU=RES Managed Accounts,OU=Accounts,DC=CONTOSO,DC=com" -SearchScope OneLevel -Filter {mail -like "*"}  -Properties Name,samaccountname,displayName,mail,cn,givenName,sn,distinguishedname,proxyAddresses,Enabled,title,JobFamily | 
Select-Object Name,samaccountname,userPrincipalName,mail,displayName,cn,givenName,sn,distinguishedname,JobFamily, @{n="proxyAddress";e={$_.proxyAddresses | Where {$_ -clike "SMTP:*"}}},Enabled,title
$disabledusers = Get-ADUser -SearchBase "OU=Disabled Accounts,OU=Accounts,DC=CONTOSO,DC=com"-SearchScope OneLevel -Filter {mail -like "*"}  -Properties Name,samaccountname,displayName,mail,cn,givenName,sn,distinguishedname,proxyAddresses,Enabled,title,JobFamily | 
Select-Object Name,samaccountname,userPrincipalName,mail,displayName,cn,givenName,sn,distinguishedname,JobFamily, @{n="proxyAddress";e={$_.proxyAddresses | Where {$_ -clike "SMTP:*"}}},Enabled,title




    $Ataatausers = foreach ($usr in $userHashTable ) {
       New-Object -TypeName PSObject -Property $usr
    }
 
 $InAtaata = $Ataatausers | Select -ExpandProperty email
Write-Host "Comparing"

#Loop through users collected above and create their accounts
foreach ($user in $Users) {#Compare existing users in Ataata with users in AD Group.
    if ($user.mail -in $InAtaata) {
           Write-Host $User.Name "already present"
       
#Check for to make sure AD Account is enabled as we don't want to add disabled accounts.
       } elseif ($User.Enabled -eq $true) {
               
        if ($user.JobFamily -eq $null) {
         $user.JobFamily = "None"}
        
        if ($user.title -eq $null) {
         $user.title = "None"}

        Write-Host "Adding " $User.Name, $User.Mail
        
        
              
              #Set Username variable
              $Username = $user.displayName
             
              #Set Email Address variable
              $UserMail = $User.Mail
             
              #Set Department variable
              $UserDept = $User.JobFamily

              #set Employee ID variable
              $UserEMPID = $user.samaccountname

              #set Employee Title
              $UserTitle = $user.title
            
             
              #Create JSON for user account creation.  Role can have the following values: DASH-NONE|DASH-VIEW|DASH-ALL. Use DASH-NONE for standard users.
              $UserJSON = @"
              {
                     "name": "$Username",
                     "empId": "$UserEMPID",
                     "email": "$UserMail",
                     "department": "$UserDept",
                     "role": "DASH-NONE",
                     "cfields":{
            "Job Title": "$UserTitle"
           
        }                     
              }
"@
      
 
              #Connect to the API and create the user account
              Invoke-RestMethod $UserURI -ContentType 'application/json' -Headers $UserHeader -Method PUT -Body $UserJSON
       } else {
   
    #Don't update disabled user
    Write-Host $User.Name "is disabled" -ForegroundColor Red
    }
}
 
 foreach ($User in $disabledusers) {
        Write-Host $User.Name,$User.Mail " should be deleted" -ForegroundColor Red
        Invoke-Restmethod https://secure.ataata.com/clientapi/v0/company/user/$($user.mail) -Headers $userheader -method DELETE

       #Delete Statement
         }


 #Loop through users collected above and check if accounts have updates
$UpdateUsers = @()

 foreach ($user in $Users) {
 
 
  if ($User.title -eq $null)
  {$User.title = "None"}

  if ($User.JobFamily -eq $null)
  {$User.JobFamily = "None"}

 if ($user.mail -in $InAtaata)
  {#Set User variables         
   $Username = $user.displayName
   $UserMail = $User.Mail
   $UserDept = $User.JobFamily
   $UserEMPID = $user.samaccountname
   $UserTitle = $user.title
             
   Write-Host "Checking for Updates" $User.Name, $User.Mail
   $ataatauser = $ataatausers | WHERE email -eq $user.mail 
   
   
 if(!($UserDept -eq $ataatauser.department)) 
 { Write-Host "Adding user to Update later " $User.Name, $User.Mail 

$UpdateUsers += $user}
 
 if (!($Username -eq $ataatauser.name))       
 {$UpdateUsers += $user}

 if (!($UserTitle -eq $ataatauser.cfields.'Job Title'))
 {$UpdateUsers += $user}

 if ($($user.Enabled) -eq $ataatauser.flags.inactive)
 {$UpdateUsers += $user}
 }
 }
 

 #Refresh Ataata token
 #Key from Ataata Admin Site
   $Key = "5a0ba85e411d0000"
   $Secret = “vFzD9f*5X*”
#Create initial authentication JSON
$Authjson = @"
{
  "key": "$key",
  "secret": "$secret"
}
"@
#URI for initial Authentication
$AuthUri = "https://secure.ataata.com/api/core/clientauthenticate"

#URI for User account creation
$UserURI = "https://secure.ataata.com/clientapi/v0/company/user"
#Authenticate and acquire token
$AuthToken = Invoke-RestMethod $AuthUri -ContentType 'application/json' -Method Post -Body $Authjson
 
#Set token variable to pass through header
$Token = $AuthToken.token
#Set User account creation header
$UserHeader = @{ "Authorization" = "Bearer $token"}

foreach ($user in $UpdateUsers) {

$Username = $user.displayName
$UserMail = $User.Mail
$UserDept = $User.JobFamily
$UserTitle = $user.title

 $UserJSON = @"
{
        "email": "$UserMail",
        "updateInfo":{
        "makeActive":true,
        "name": "$Username",
        "department": "$UserDept",
        "cfields":{
            "Job Title": "$UserTitle"
      
              }
    }
}
"@
               
Write-Host "Updating User " $User.Name, $User.Mail -ForegroundColor Cyan
Invoke-RestMethod $UserURI -ContentType 'application/json' -Headers $UserHeader -Method POST -Body $UserJSON
            

}