# Etern Security OS 1.0 - release notes

Base: Debian 13 "trixie", amd64. Boot: official Debian installer ISO (BIOS and UEFI, Secure Boot works). First version.
Status: never built or booted yet.

## Contents

- Official Debian installer with Etern branding; desktop XFCE installed from the Internet.
- Disk encryption through the Debian installer ("encrypted LVM").
- `nftables` firewall (inbound blocked), SSH off by default, `fail2ban`.
- Kernel hardening (`sysctl`, boot options), AppArmor, `auditd`, strong passwords.
- `etern-update`, `etern-check` (nightly), AIDE file check (nightly), optional `etern-lockdown`.
- 100+ languages (`etern-language`).

## Known limits

- Secure Boot is not supported.
- Not yet tested on a running system. Report problems through the repository issues.
