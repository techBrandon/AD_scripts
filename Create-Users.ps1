 # Requires: Active Directory module
Import-Module ActiveDirectory

# Placeholder for your target OU
# Replace this with the actual Distinguished Name of the OU
$ou = "OU=TestUsers,DC=essos,DC=local"

# List of sample names
# I used: https://github.com/danielmiessler/SecLists/blob/master/Usernames/Names/names.txt
$names = Get-Content C:\Users\vagrant\Documents\names.txt

# Number of users to create
$userCount = 1000

# Loop to create users
# Note, there may be collisions with display name but the script will just move along.
for ($i = 1; $i -le $userCount; $i++) {
    $first = Get-Random -InputObject $names
    $last = Get-Random -InputObject $names
    $number = Get-Random -Minimum 100 -Maximum 999

    $username = "$($first.ToLower()).$($last.ToLower())$number"
    $displayName = "$first $last"
    $email = "$username@example.com"
    $passwordPlain = -join ((65..90) + (97..122) + (48..57) | Get-Random -Count 10 | ForEach-Object {[char]$_})
    $securePassword = ConvertTo-SecureString $passwordPlain -AsPlainText -Force

    # Create the user in AD
    New-ADUser -Name $displayName `
               -GivenName $first `
               -Surname $last `
               -DisplayName $displayName `
               -SamAccountName $username `
               -UserPrincipalName "$username@essos.local" `
               -EmailAddress $email `
               -AccountPassword $securePassword `
               -Enabled $true `
               -Path $ou `
               -ChangePasswordAtLogon $false `
               -PasswordNeverExpires $true
    
    # Optional: Output progress
    Write-Host "Created AD user: $username (Password: $passwordPlain)"
    $user = [PSCustomObject]@{
        Username  = $username
        Email     = $displayName
        Password  = $passwordPlain
    }

    $users += $user
}
$users | Export-Csv -Path "mock-users.csv" -NoTypeInformation 
