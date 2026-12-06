<p align="center">
  <img src="assets/etern-logo.png" width="140" alt="Etern Security OS logo">
</p>

# Etern Security OS

**Enduring • Defensive • Hardened**

This is the top level of the source repository of Etern Security OS, a security
operating system. [Italiano](README.it.md)

Etern Security OS is an installable operating system built on
**Debian 13 "trixie"** (amd64), with the XFCE desktop, a default-deny firewall
(`nftables`), AppArmor, auditing, optional full-disk encryption (LUKS2) and a set
of defensive security tools.

> **Version 1.0, first version.** It has **never been built or booted yet**:
> the first build runs on GitHub Actions. Use it on a test computer or from a USB drive.

## Security in short

| Area | What is there |
| --- | --- |
| Network | `nftables`: all inbound traffic blocked, SSH off by default (key only when enabled), `fail2ban` |
| Kernel | ASLR, hidden kernel pointers, restricted `dmesg`, `ptrace` and eBPF, memory-initialisation boot options |
| Access | AppArmor, strong passwords (`pwquality`), `sudo` with log, root locked, `auditd` rules |
| Disk | LUKS2 encryption proposed by the installer |
| Control | `etern-check` and `aide` every night, `etern-update`, optional `etern-lockdown` |

See [`docs/HARDENING.md`](docs/HARDENING.md) for exactly what is and is not covered.

## What is in the repository

| Path | Contents |
| --- | --- |
| `.github` | CI workflows, issue and pull request templates. |
| `assets` | Branding: logo, wordmark, wallpapers, icon, boot animation. |
| `docs` | Installation, build, architecture and hardening documentation. |
| `live` | Package lists, protections (files laid out like `/`), `preseed.cfg` and `etern-postinstall.sh`. |
| `release` | Release procedure and release notes. |
| `scripts` | `build-etern-iso.sh`, the ISO builder. |
| `tests` | `check.sh`, quick checks on the repository. |
| `tools` | Support scripts, e.g. `verify-iso.sh`. |
| `LICENSE` | GNU GPL v3 license. |
| `NOTICE.md` | Third-party software, trademarks and branding. |

## Trying the image

1. Download the `.iso` file: from the [Releases](../../releases) page it comes as a single, ready-to-use file.
   If you take it from the `build-iso` workflow Artifacts instead, GitHub wraps it in a ZIP you must extract first.
   To check it: `sh tools/verify-iso.sh etern-security-os-1.0-amd64.iso <SHA256>`, using the hash from the release notes.
2. Write the image to a USB drive of at least 8 GB with [Rufus](https://rufus.ie) in **DD Image** mode. The drive is erased.
3. Boot in **UEFI** mode (disable Secure Boot if it does not start).
4. The live session logs in by itself: user `admin`, password `admin` (test only).

The disk installer (UEFI only) **erases the selected disk**. It asks whether to
encrypt the disk and for a new password. See [`docs/INSTALL.md`](docs/INSTALL.md).

## Building

The ISO is built inside a Debian 13 container by the
[`build-iso`](.github/workflows/build-os.yml) workflow. On a Debian 13 host, as root:

```sh
./scripts/build-etern-iso.sh
```

See [`docs/BUILD.md`](docs/BUILD.md) and [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

## License

The original code and documentation of this repository are under the GNU GPL v3 or
later ([`LICENSE`](LICENSE)). Debian and the other included software keep their own
licenses: see [`NOTICE.md`](NOTICE.md).
