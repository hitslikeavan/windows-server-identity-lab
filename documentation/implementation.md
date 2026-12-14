[← Project overview](../README.md) · [Troubleshooting](troubleshooting.md) · [Security and rollback](security-considerations.md)

# Testing identity and Group Policy in a Windows domain

**Implementation guide** · Personal home lab

I installed AD DS, promoted the server, configured DNS, created organizational units and security groups and tested password, lockout and user restrictions. I verified the Control Panel restriction with a domain sign-in and policy refresh.

![User OU · Security filter · Policy in scope? · Expect absence · Confirm application](../diagrams/decision.svg)

**On this page**  
Rebuild the isolated exercise · Separate domain-wide and user-scoped policy · Validate from Windows 11 · Technical references

## Rebuild the isolated exercise

1. Create an isolated virtual network and two disposable VMs. Use separate local recovery credentials that stay outside this repository. Install Windows Server 2022, give it a stable lab address and configure DNS for the domain. Use Windows 11 Pro or Enterprise for the member workstation.
2. In Server Manager install **Active Directory Domain Services** and management tools. Promote the first server to a new test forest with DNS. This recreation uses `lab.example.test`. Keep the recovery password in a secure local store. Restart, sign in and check directory and DNS health.
3. Model two fictional regions and separate Users, Workstations and Servers OUs. The planning command runs on a workstation without AD. The apply mode requires the exact isolated domain, ActiveDirectory module and appropriate delegated rights. Preview before creating anything.

```powershell
./scripts/New-LabStructure.ps1 | Format-Table
# Inside the matching lab only
./scripts/New-LabStructure.ps1 -Apply -WhatIf
```

To create the approved empty OUs, run `./scripts/New-LabStructure.ps1 -Apply` and review each prompt. The script targets one domain controller and leaves current objects in place. Create two nonprivileged test users in West and one in East. Add only the first West account to the restriction group.

## Separate domain-wide and user-scoped policy

Configure domain-account password and lockout settings at the appropriate domain scope. The historical exercise used a minimum length, complexity, history and lockout controls. It was a learning exercise, not a current security baseline.

Create a separate user GPO and enable **Prohibit access to Control Panel and PC settings**. Link it to the West Users OU. Allow the target group to read and apply the GPO. Retain the necessary computer read access for user-policy retrieval. Check the filter with an excluded test user. This model assumes one direct link and no loopback or enforced inheritance.

## Validate from Windows 11

Use the lab's AD-aware DNS service. Verify discovery before joining. After the join, restart, sign in with each test account and collect user policy results.

```powershell
Resolve-DnsName -Type SRV _ldap._tcp.dc._msdcs.lab.example.test
./scripts/Test-DomainClient.ps1
gpupdate /target:user /force
gpresult /scope user /r
```

The expected positive result includes the GPO in the applied list and a blocked Control Panel. The excluded account should remain unaffected. Compare that behavior with `./scripts/Get-PolicyScope.ps1`. The simplified model does not calculate Windows Effective Access.

## Technical references

[Group Policy processing](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/group-policy/group-policy-processing) · [AD DNS guidance](https://learn.microsoft.com/en-us/troubleshoot/windows-server/networking/best-practices-for-dns-client-settings) · [Group Policy results](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/gpresult)
