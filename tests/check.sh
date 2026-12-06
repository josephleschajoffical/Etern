#!/bin/sh
# Controlli rapidi sul repository Etern Security OS
cd "$(dirname "$0")/.." || exit 1
ERR=0
fail() { echo "ERRORE: $1"; ERR=1; }

for f in live/preseed.cfg live/etern-postinstall.sh kernel/etern-hardening.config .github/workflows/build-kernel.yml LICENSE VERSION README.md README.it.md NOTICE.md CHANGELOG.md ROADMAP.md ROADMAP.it.md SECURITY.md index.html \
  scripts/build-etern-iso.sh tools/verify-iso.sh docs/BUILD.md docs/INSTALL.md docs/ARCHITECTURE.md docs/HARDENING.md \
  release/README.md release/RELNOTES.md .github/workflows/unpack.yml .github/workflows/build-os.yml .github/workflows/check.yml \
  live/config/package-lists/etern-base.list.chroot live/config/package-lists/etern-desktop.list.chroot \
  assets/etern-logo.png assets/etern-icon.png assets/etern-wallpaper.png assets/etern-wordmark.png assets/etern-boot-animation.mp4; do
  [ -f "$f" ] || fail "file mancante: $f"
done

for f in scripts/*.sh tests/*.sh tools/*.sh live/*.sh live/config/hooks/live/*.hook.chroot; do
  [ -f "$f" ] || continue
  if head -1 "$f" | grep -q bash; then bash -n "$f" || fail "sintassi: $f"; else sh -n "$f" || fail "sintassi: $f"; fi
done
for f in live/config/includes.chroot/usr/local/sbin/* live/config/includes.chroot/usr/local/bin/*; do
  [ -f "$f" ] || continue
  if head -1 "$f" | grep -q bash; then bash -n "$f" || fail "sintassi: $f"; else sh -n "$f" || fail "sintassi: $f"; fi
done

for l in live/config/package-lists/*.list.chroot; do
  grep -v '^[[:space:]]*#' "$l" | grep -q '[^[:space:]]' || fail "elenco vuoto: $l"
done

if grep -rIl "$(printf '\r')" --exclude-dir=.git . 2>/dev/null | grep -q .; then fail "file con fine riga CRLF"; fi
if grep -rIn -i "freebsd" --include=*.md --include=*.html --include=*.yml . | grep -v -i "NOTICE\|CHANGELOG" | grep -q .; then fail "riferimento a FreeBSD rimasto"; fi

[ "$ERR" -eq 0 ] && echo "Tutti i controlli superati." || exit 1
