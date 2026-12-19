<#
.SYNOPSIS
    Offboards a user: removes all group memberships, disables the account,
    and moves it to the Disabled Users OU.

.NOTES
    This is the fixed version of my offboarding script. My first version only
    disabled the account and moved it, and left all group memberships in place.
    If that account were ever re-enabled, it would come back with full access.
    See "The mistake I made" in Documentation/05-UserProvisioning.md.

    Order matters: remove groups first, then disable, then move. That way there's
    never a moment where a disabled account still holds its old access.

.EXAMPLE
    .\DisableUser.ps1 -Username "priya.sharma"
#>

param(
    [Parameter(Mandatory=$true)][string]$Username
)

Import-Module ActiveDirectory

$disabledOU = "OU=Disabled Users,DC=corp,DC=local"

$user = Get-ADUser -Identity $Username -Properties MemberOf -ErrorAction SilentlyContinue

if (-not $user) {
    Write-Host "User $Username not found."
    exit
}

# Step 1: Remove all group memberships first.
$groups = $user.MemberOf
foreach ($group in $groups) {
    Remove-ADGroupMember -Identity $group -Members $Username -Confirm:$false
    Write-Host "Removed $Username from $group"
}

# Step 2: Disable the account.
Disable-ADAccount -Identity $Username
Write-Host "Disabled account: $Username"

# Step 3: Move to the Disabled Users OU.
Move-ADObject -Identity $user.DistinguishedName -TargetPath $disabledOU
Write-Host "Moved $Username to $disabledOU"

Write-Host "Offboarding complete for $Username."
Write-Host "Account retained for audit/retention purposes - delete manually after the retention period."
