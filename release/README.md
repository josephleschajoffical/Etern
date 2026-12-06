# Release procedure

1. Update `VERSION` and add the version to `CHANGELOG.md`.
2. Run `sh tests/check.sh`; it must print "Tutti i controlli superati."
3. Run the `build-iso` workflow (Actions) and wait for it to finish. The output is the artifact
   `etern-security-os-iso`, holding the ISO alone (GitHub wraps artifacts in a ZIP at download time),
   plus the same `.iso` attached to the `v<version>` release for a direct, ZIP-free download.
4. Verify the image: `sh tools/verify-iso.sh etern-security-os-<version>-amd64.iso <SHA256>`, using the
   hash printed by the build and published in the release notes.
5. Boot the ISO in a virtual machine (UEFI and BIOS) and on a test PC, and try the disk installer
   with and without encryption.
6. Publish `RELNOTES.md` with the release; the ISO size and SHA256 are already in the release notes.
