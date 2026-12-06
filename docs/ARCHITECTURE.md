# Architecture

Etern Security OS is a Debian 13 "trixie" (amd64) live image built with Debian's `live-build`
by `scripts/build-etern-iso.sh`. Version 1.0. Never built or booted yet.

## Repository layout

| Path | Role |
| --- | --- |
| `scripts/build-etern-iso.sh` | Installs the tools, prepares the work folder, runs `lb config` and `lb build`. |
| `live/config/package-lists/` | Package lists (`etern-base`, `etern-desktop`). A missing package is skipped with a warning. |
| `live/config/hooks/live/` | Scripts run inside the image while it is built (user, services, hardening, Plymouth). |
| `live/config/includes.chroot/` | Files copied into the image, laid out like `/`. |
| `assets/` | Images copied into the image by the build script. |

## Image

- The ISO is the official Debian 13 netinst ISO, downloaded and checked against the official `SHA256SUMS`, then modified with `xorriso`.
- All original files and folders are kept (`install.amd`, `pool`, `dists`, `firmware`, `isolinux`, `boot`, `EFI`...). Added: the folder `etern/`
  (`preseed.cfg` and `overlay.tar.gz`); changed: menu texts and splash images, `md5sum.txt`, volume name `ETERN_OS`.
- The install entries start the official installer with `auto=true priority=critical file=/cdrom/etern/preseed.cfg`: the preseed sets the archive
  (with `non-free-firmware`), locks root, installs the `standard` and `xfce-desktop` tasks plus the Etern package list.
  Language, keyboard, disk (including "encrypted LVM"), user name and password stay interactive.
- `preseed/late_command` unpacks `overlay.tar.gz` (the protections in `live/config/includes.chroot`) into the installed system and runs
  `etern-postinstall.sh`: enables the services, sets the Plymouth theme and rebuilds GRUB and the initramfs.
- Secure Boot: works with the official signed shim of the Debian installer.

## Tools

| Tool | Purpose |
| --- | --- |
| `etern-update` | `apt full-upgrade`, `debsecan`, refreshes the AIDE record. |
| `etern-check` | Security report saved in `/var/log/etern-check-*.txt` (last 30 kept), also nightly (`etern-check.timer`). |
| `etern-integrity` | AIDE: first run records the files, later runs compare (`etern-integrity.timer`, nightly). |
| `etern-lockdown` | `kernel.modules_disabled=1` after boot (`etern-lockdown.service`), off by default. |
| `etern-enable-ssh` | Opens SSH in the firewall and starts `ssh` (key only). |
| `etern-language` | Language and keyboard choice, 100+ languages (`locales-all`). |

## Base system

- Packages come from the Debian archive at build time, so versions are not pinned and the image is not bit-for-bit reproducible.
- The installed system keeps receiving security updates from `deb.debian.org` and `security.debian.org`.
