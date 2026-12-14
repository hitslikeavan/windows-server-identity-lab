#requires -Version 5.1
# Lab member workstation only. No credential parameters or trust repair.
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
$system=Get-CimInstance -ClassName Win32_ComputerSystem
if ($system.Domain -ne 'lab.example.test' -or $system.DomainRole -ne 1) { throw 'Expected a joined lab workstation.' }
$records=@(Resolve-DnsName -DnsOnly -Type SRV -Name '_ldap._tcp.dc._msdcs.lab.example.test' |
    Where-Object { $_.Type -eq 'SRV' })
[pscustomobject]@{DomainJoined=$system.PartOfDomain;ControllerRecords=$records.Count;Trust=(Test-ComputerSecureChannel)}
