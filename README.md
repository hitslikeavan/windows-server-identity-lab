# Testing identity and Group Policy in a Windows domain

![Windows Server 2022 · AD DS · DNS · Group Policy · VMware](diagrams/technologies.svg)

**Personal home lab** · Personal home lab · [Implementation](documentation/implementation.md) · [Troubleshooting](documentation/troubleshooting.md) · [Security](documentation/security-considerations.md)

## Project overview

I built a Windows Server 2022 domain in VMware, organized users and computers into organizational units, joined a Windows 11 client and tested a user policy by signing in with a domain account.

### Business problem

I wanted to understand why a domain user could authenticate successfully but still receive the wrong desktop restrictions. A policy can exist and look correct in the editor while missing its intended users.

### What I did

I installed AD DS, promoted the server, configured DNS, created organizational units and security groups and tested password, lockout and user restrictions. I verified the Control Panel restriction with a domain sign-in and policy refresh.

## Results and business impact

The Windows 11 client joined the domain and I confirmed a successful domain sign-in and application of the targeted Control Panel restriction. The new scripts recreate a smaller fictional layout. They do not assert that this particular lab domain was provisioned during the portfolio build.

> **Evidence note** — The demonstration uses synthetic inputs. Its results are separate from my historical observations above.

## Architecture and workflow

```mermaid
flowchart TD
  A["Isolated VMware network"] --> B["Windows Server 2022"]
  A --> C["Windows 11 client"]
  B --> D["AD DS and DNS"]
  C --> E["Resolve controller records"]
  D --> E
  E --> F["Join and sign in"]
  D --> G["OU link and group permissions"]
  G --> H["Resultant Set of Policy"]
  F --> H
```

The scope exercise represents a single direct link and an explicit group filter.

## Implementation

Model the OU layout, verify domain discovery, then compare an included user and a control account.

[Read the step-by-step guide](documentation/implementation.md) · [Workflow SVG](diagrams/workflow.svg) · [Decision diagram](diagrams/decision.svg)

### Run the demonstration

From the repository root, use Windows PowerShell 5.1 or PowerShell 7 on Windows. This command reads local examples and requires no tenant credentials.

```powershell
./scripts/Get-PolicyScope.ps1 | Format-Table -AutoSize
```

![Synthetic PowerShell results for Personal home lab](screenshots/lab-results.png)

**How to read the result.** Lab-05 passed the modeled scope checks but the observed policy was absent. Compare it with Lab-02, where absence is exactly what the group filter predicts.

[Captured JSON](examples/observed.json) · [Standalone HTML report](examples/report.html) · [Test cases](tests/Project.Tests.ps1)

## Scripts and source code

| File | Purpose |
|---|---|
| [New-LabStructure.ps1](scripts/New-LabStructure.ps1) | Returns a nine-OU plan offline. Optional apply mode targets only the fixed test domain. |
| [Test-DomainClient.ps1](scripts/Test-DomainClient.ps1) | Checks joined state, controller discovery and secure channel on the lab workstation. |
| [Get-PolicyScope.ps1](scripts/Get-PolicyScope.ps1) | Compares expected and observed results in a deliberately limited single-link model. |

<details>
<summary>Verify the example and inspect the workflow</summary>

Run `./tests/Verify.ps1` from the project root with Pester installed. It parses the PowerShell files, compares the demonstration with the captured output and runs the [project tests](tests/Project.Tests.ps1). The [Windows workflow](.github/workflows/checks.yml) supports manual runs and relevant pull requests. It checks both PowerShell hosts and runs PSScriptAnalyzer when available.

Treat any optional connected step in the implementation guide as a separate lab exercise.

</details>

## Challenges and troubleshooting

**The client can ping the server but cannot join.** IP reachability alone does not establish domain discovery. Check the client's resolver, SRV records and time. Confirm controller discovery followed by a domain sign-in.

[Review the other failure cases and validation steps](documentation/troubleshooting.md)

## Security considerations

**Isolation.** This is a home lab. Use an isolated virtual switch, fictional users and a test namespace. Keep directory services, DHCP and lab credentials away from production networks. The offline scope model needs no privileged identity.

[Deployment boundaries and rollback](documentation/security-considerations.md)

## What I learned

In the original lab I used an external resolver as an alternate DNS server. I would change that today. Domain members need resolvers that know the AD namespace. I would keep external resolution behind DNS forwarders and test the domain controller locator records directly.

### Skills demonstrated

Virtualization, domain services, OU and security group design, DNS resolution, Group Policy targeting and validation.

### Future improvements

I would add a second domain controller on a separate failure domain, test replication and perform a documented system-state recovery exercise before exploring certificate enrollment.

---

[Change log](CHANGELOG.md) · [Portfolio](https://github.com/hitslikeavan/hitslikeavan)
