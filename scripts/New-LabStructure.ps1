#requires -Version 5.1
<#
.SYNOPSIS
Plan a small OU hierarchy. Changes are disabled unless -Apply is supplied.
.DESCRIPTION
Requires the ActiveDirectory module for -Apply. The fixed test DNS name
and one writable DC constrain all lookups and writes. No existing OU is moved.
#>
[CmdletBinding(SupportsShouldProcess,ConfirmImpact='High')]
param([switch]$Apply)
$ErrorActionPreference='Stop'
$base='DC=lab,DC=example,DC=test'
$plan=@([pscustomobject]@{Name='Groups';Path=$base})
foreach ($region in 'West','East') {
    $plan+=[pscustomobject]@{Name=$region;Path=$base}
    foreach ($leaf in 'Users','Workstations','Servers') {
        $plan+=[pscustomobject]@{Name=$leaf;Path="OU=$region,$base"}
    }
}
if (!$Apply) { return $plan }
Import-Module ActiveDirectory -ErrorAction Stop
$domain=Get-ADDomain
if ($domain.DistinguishedName -ne $base) { throw 'Use only the isolated lab.example.test domain.' }
$dc=$domain.PDCEmulator
foreach ($item in $plan) {
    $dn="OU=$($item.Name),$($item.Path)"
    # Match a fixed, internally built DN on the same DC after each operation.
    $found=Get-ADOrganizationalUnit -Server $dc -LDAPFilter "(distinguishedName=$dn)" -SearchBase $base
    if ($found) { Write-Verbose "Exists $dn"; continue }
    if ($PSCmdlet.ShouldProcess($dn,'Create protected OU')) {
        New-ADOrganizationalUnit -Server $dc -Name $item.Name -Path $item.Path -ProtectedFromAccidentalDeletion $true
    }
}
