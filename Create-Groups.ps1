 # Requires: Active Directory module
Import-Module ActiveDirectory
Start-Transcript C:\Users\vagrant\Documents\transcript.txt -force

# Function to help identify now long parts of a script runs. 
Function Write-Status {
  Param
  (
    [string]$Message,
    [alias("Fore", "ForegroundColor", "Color")]
    [string]$TextColor,
    [switch]$Date
  )

  IF (!$TextColor) {
    $TextColor = 'Cyan'
  }

  $FunctionDateTime = Get-Date -Format "MM/dd/yyyy HH:mm"

  Write-Host "[$FunctionDateTime] $Message " -Fore $TextColor
}
Write-Status "Starting Script"

# Customize these:
$groupCount = 20                                # Number of groups to create
$minMembersPerGroup = 3                         # Minimum members per group
$maxMembersPerGroup = 60                        # Maximum members per group
$groupOu = "OU=TestGroups,DC=essos,DC=local"    # Target OU for groups

# Optional: narrow user pool to users from a specific OU (e.g., recently created test users)
$userSearchBase = "OU=TestUsers,DC=essos,DC=local"
Write-Status "Building large user list"
$allUsers = Get-ADUser -Filter * -SearchBase $userSearchBase
Write-Status "Large user list completed"

# Fallback if no users found
if (-not $allUsers) {
    Write-Warning "No users found in the specified user OU. Using all users in the domain."
    $allUsers = Get-ADUser -Filter * -Properties SamAccountName
}

# Create groups and add members
for ($i = 1; $i -le $groupCount; $i++) {
    $groupName = "TestGroup_$i"
    $groupDescription = "Randomly generated security group #$i"

    # Create the security group
    New-ADGroup -Name $groupName `
                -SamAccountName $groupName `
                -GroupScope Global `
                -GroupCategory Security `
                -Path $groupOu `
                -Description $groupDescription `
                -PassThru |
    Out-Null

    Write-Status "Created group: $groupName"

    # Randomly select members
    $memberCount = Get-Random -Minimum $minMembersPerGroup -Maximum ($maxMembersPerGroup + 1)
    $members = $allUsers | Get-Random -Count $memberCount

    foreach ($member in $members) {
        try {
            Add-ADGroupMember -Identity $groupName -Members $member.SamAccountName -ErrorAction Stop
            #Write-Host "  Added member: $($member.SamAccountName)"
        } catch {
            Write-Warning "  Failed to add $($member.SamAccountName) to $groupName $_"
        }
    }
    Write-Status "Added $memberCount users to $groupName"
}
Stop-Transcript 
