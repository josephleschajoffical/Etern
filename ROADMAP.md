# Roadmap

An item is checked only when it is done and verified. [Italiano](ROADMAP.it.md)

## Phase 0 – Foundations
- [x] Name, logo, wordmark, 4K wallpapers, icon and boot animation
- [x] License (GNU GPL v3) for the original code
- [x] Base: Debian 13 "trixie", amd64
- [x] Desktop: XFCE

## Phase 1 – A base that boots
- [x] Build script producing an ISO with live-build (automated on GitHub Actions)
- [ ] First successful build
- [ ] Boots in a virtual machine (UEFI and BIOS)
- [ ] Boots on physical hardware from USB
- [ ] Default user and first boot documented

## Phase 2 – Desktop and branding
- [ ] Desktop configured and verified at boot
- [ ] Wallpaper, icon, boot screen and animation visible in the running system
- [ ] Branded boot menu

## Phase 3 – Disk installation
- [ ] Guided installation to a physical disk (UEFI), tested, with and without encryption
- [ ] Tested on at least two physical machines
- [x] Interface language selection (`etern-language`, 100+ languages)

## Phase 4 – Hardening
- [x] Default-deny firewall, AppArmor, auditd, sysctl hardening
- [ ] Each protection verified on a running system
- [ ] Verify Secure Boot on real hardware

## Future
- Run Firefox and network services in sandboxes (for example `firejail` or `bubblewrap`)
- Optional kernel hardening options and more AppArmor profiles
