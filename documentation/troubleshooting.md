[← Project overview](../README.md) · [Implementation](implementation.md) · [Security and rollback](security-considerations.md)

# Troubleshooting guide

I wanted to understand why a domain user could authenticate successfully but still receive the wrong desktop restrictions. A policy can exist and look correct in the editor while missing its intended users.

| Symptom | How I would isolate it | Validation |
|---|---|---|
| The client can ping the server but cannot join | IP reachability alone does not establish domain discovery. Check the client's resolver, SRV records and time. | Confirm controller discovery followed by a domain sign-in. |
| Policy exists but does not apply | Verify the user object's OU, security filtering, read access and user versus computer scope. | Compare gpresult for an included and excluded test identity. |
| Group membership changed mid-session | Refresh the sign-in context and compare group membership before forcing another policy update. | Verify an expected policy change in a new session. |
| An excluded identity is restricted | Look for another link, inherited policy or loopback processing. | Trace the winning GPO and repeat the negative control. |

## Reproduce the decision

![Annotated synthetic output](../screenshots/lab-results.png)

Lab-05 passed the modeled scope checks but the observed policy was absent. Compare it with Lab-02, where absence is exactly what the group filter predicts.

[Inspect the captured rows](../examples/observed.json) · [Open the test cases](../tests/Project.Tests.ps1)

## Historical boundary

The Windows 11 client joined the domain and I confirmed a successful domain sign-in and application of the targeted Control Panel restriction. The new scripts recreate a smaller fictional layout. They do not assert that this particular lab domain was provisioned during the portfolio build.
