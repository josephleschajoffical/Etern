# Hardening

This page lists what Etern Security OS does. Nothing here has been verified on a running system yet (version 1.0 was never booted).
No system is immune to attacks.

## What is configured

| Protection | Where | What it does |
| --- | --- | --- |
| Firewall | `live/config/includes.chroot/etc/nftables.conf` | Inbound traffic dropped by default; loopback, established connections, DHCP reply and basic ICMP allowed; spoofed addresses dropped; forwarding dropped. |
| SSH | `etc/ssh/sshd_config.d/etern.conf` | Off by default. When enabled with `etern-enable-ssh`: keys only, no root, group `sudo` only, 3 tries, no forwarding, new connections rate-limited. |
| Ban of attackers | `etc/fail2ban/jail.d/etern.local` | `fail2ban` bans addresses that fail SSH logins (3 tries, 1 hour) using `nftables`. |
| Kernel and network | `etc/sysctl.d/99-etern-hardening.conf` | ASLR, `kptr_restrict`, `dmesg_restrict`, `ptrace_scope=2`, no unprivileged eBPF, `kexec` off, SysRq off, protected links and FIFOs, SYN cookies, no redirects or source routing, reverse-path filter. |
| Boot options | `etc/default/grub.d/etern.cfg` and live boot line | `apparmor=1 security=apparmor slab_nomerge init_on_alloc=1 init_on_free=1 page_alloc.shuffle=1 randomize_kstack_offset=on vsyscall=none debugfs=off`. |
| AppArmor | packages `apparmor`, `apparmor-profiles(-extra)` | Mandatory access control with the Debian profiles. |
| Audit | `etc/audit/rules.d/etern.rules` | Records changes to users, `sudo`, SSH, cron, kernel modules, clock and use of `sudo`/`su`. |
| Passwords | `etc/security/pwquality.conf` | Minimum 12 characters, three character classes. The installer also requires 12 characters. |
| `sudo` | `etc/sudoers.d/etern` | Log in `/var/log/sudo.log`, 3 tries, 5 minute timeout, pty. Root account locked. |
| Rare modules | `etc/modprobe.d/etern-blacklist.conf` | `dccp`, `sctp`, `rds`, `tipc`, `cramfs`, `jffs2`, `hfs`, FireWire and Thunderbolt disabled. |
| Core dumps | `etc/security/limits.d/etern.conf` | Disabled. |
| Default umask | `/etc/login.defs` | 027. |
| Disk encryption | Debian installer | "Guided - encrypted LVM" (LUKS) chosen by you in the installer. `/boot` is not encrypted. |
| Updates | `etc/apt/apt.conf.d/20etern-auto-upgrades`, `etern-update` | Automatic security updates (`unattended-upgrades`, no automatic reboot); `debsecan` for known vulnerabilities. |
| Nightly check | `etern-check.timer` | Runs `etern-check` every night and keeps the last 30 reports. |
| File integrity | `etern-integrity.timer` | AIDE records the files the first night, then compares every night; changes go to the journal (`journalctl -t etern-integrity`). `etern-update` refreshes the record. |
| Kernel module lock | `sudo etern-lockdown on` | `kernel.modules_disabled=1` after boot. **Off by default**: with it, a USB drive or device plugged in later may not work. |

## Not used, or not covered

- `/boot` is not encrypted.
- Applications such as Firefox are not sandboxed beyond what Debian provides (planned: see `ROADMAP.md`).
- The ISO uses the Debian kernel. A hardened kernel can be built with the `build-kernel` workflow (`kernel/etern-hardening.config`); it is not in the ISO yet and was never run.
- Protection against physical access to a running or unlocked computer is not covered.
