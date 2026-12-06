#!/bin/sh
# Verify an Etern ISO against a known SHA256.
#
# Usage:
#   sh tools/verify-iso.sh file.iso <sha256>   # hash from the release notes or build log
#   sh tools/verify-iso.sh file.iso            # hash from file.iso.sha256, if present
#
# The build no longer writes a .sha256 file next to the ISO: the hash is printed
# by the build and published in the release notes. Both forms still work.
# Works on Linux (sha256sum), FreeBSD (sha256) and macOS (shasum).

iso="$1"
expected="$2"
[ -n "$iso" ] && [ -f "$iso" ] || { echo "usage: $0 file.iso [sha256]" >&2; exit 2; }

if [ -n "$expected" ]; then
    # Accept the hash as given, with or without surrounding text.
    expected="$(printf '%s' "$expected" | sed -n 's/.*\([0-9a-fA-F]\{64\}\).*/\1/p')"
    [ -n "$expected" ] || { echo "not a SHA256 hash: $2" >&2; exit 2; }
else
    sumfile="${iso}.sha256"
    [ -f "$sumfile" ] || { echo "no hash given and no $sumfile; pass the SHA256 from the release notes" >&2; exit 2; }
    # The .sha256 file holds "SHA256 (name) = <hash>".
    expected="$(sed -n 's/.*= *\([0-9a-fA-F]\{64\}\).*/\1/p' "$sumfile" | head -1)"
    [ -n "$expected" ] || { echo "cannot read hash from $sumfile" >&2; exit 2; }
fi

if command -v sha256 >/dev/null 2>&1; then
    actual="$(sha256 -q "$iso")"
elif command -v sha256sum >/dev/null 2>&1; then
    actual="$(sha256sum "$iso" | cut -d' ' -f1)"
else
    actual="$(shasum -a 256 "$iso" | cut -d' ' -f1)"
fi

# Compare case-insensitively.
expected="$(printf '%s' "$expected" | tr 'A-F' 'a-f')"
actual="$(printf '%s' "$actual" | tr 'A-F' 'a-f')"

if [ "$actual" = "$expected" ]; then
    echo "OK: $iso"
else
    echo "FAILED: checksum mismatch for $iso" >&2
    echo "  expected: $expected" >&2
    echo "  actual:   $actual" >&2
    exit 1
fi
