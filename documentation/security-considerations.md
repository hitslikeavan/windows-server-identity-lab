[← Project overview](../README.md) · [Implementation](implementation.md) · [Troubleshooting](troubleshooting.md)

# Security and rollback

**Isolation.** This is a home lab. Use an isolated virtual switch, fictional users and a test namespace. Keep directory services, DHCP and lab credentials away from production networks. The offline scope model needs no privileged identity.

**Least privilege.** Use separate build and test accounts. OU creation is opt-in and limited to the fixed lab domain. Do not publish domain exports, recovery secrets, certificates or identifying screenshots.

**Rollback.** Back up the test GPO and record its links before changes. Revert the test link and confirm the control account's state after policy refresh. Remove only empty OUs that the exercise created after checking their contents. Use supported AD-aware recovery for a domain controller.

## Scope of verification

The bundled test suite uses synthetic inputs and temporary local files. It does not check a live tenant, deploy software or change enterprise settings. The decision table and screenshot were produced for this portfolio. No production export is included.
