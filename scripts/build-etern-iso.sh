#!/bin/sh
# ==============================================================================
# ETERN SECURITY OS - ISO builder, partendo dall'ISO ufficiale di Debian 13
#
# Si scarica l'ISO ufficiale (netinst) di Debian, se ne
# controlla l'impronta SHA256, e la si personalizza con xorriso senza toccare
# l'installatore ufficiale (install.amd, pool, dists...):
#   - marchio Etern nel menu di avvio e nome del volume
#   - installazione automatica con le impostazioni di sicurezza (preseed)
#   - protezioni Etern (firewall, sysctl, AppArmor, audit...) copiate nel sistema
# Va eseguito come root su Debian 13 (anche in un container debian:trixie) con rete.
# Risultato: Etern-Security-OS-1.0-amd64.iso e il file .sha256 nella radice.
# ==============================================================================
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
ASSETS_DIR="${REPO_DIR}/assets"
LIVE_DIR="${REPO_DIR}/live/config"
WORK="/var/tmp/etern-remaster"
OUTPUT_ISO="${REPO_DIR}/Etern-Security-OS-1.0-amd64.iso"
BASE_URL="https://cdimage.debian.org/debian-cd/current/amd64/iso-cd"

[ "$(id -u)" -eq 0 ] || { echo "Errore: eseguire come root." >&2; exit 1; }

echo ">>> [1/7] Strumenti..."
export DEBIAN_FRONTEND=noninteractive
for f in /etc/apt/sources.list.d/debian.sources; do
    [ -f "$f" ] && sed -i 's/^Components: .*/Components: main contrib non-free-firmware/' "$f"
done
apt-get update
apt-get install -y --no-install-recommends xorriso curl ca-certificates imagemagick coreutils sed grep tar gzip

echo ">>> [2/7] ISO ufficiale di Debian..."
rm -rf "${WORK}"; mkdir -p "${WORK}/src" "${WORK}/cfg"
cd "${WORK}"
curl -fsSL "${BASE_URL}/SHA256SUMS" -o SHA256SUMS
LINE="$(grep -E ' \*?debian-[0-9.]+-amd64-netinst\.iso$' SHA256SUMS | head -1)"
[ -n "$LINE" ] || { echo "ERRORE: ISO netinst non trovata nell'elenco ufficiale." >&2; exit 1; }
ISO_NAME="$(echo "$LINE" | sed 's/^[^ ]* \*\?//')"
ISO_HASH="$(echo "$LINE" | cut -d' ' -f1)"
echo "Uso: ${ISO_NAME}"
curl -fL --retry 3 "${BASE_URL}/${ISO_NAME}" -o base.iso
echo "${ISO_HASH}  base.iso" | sha256sum -c - || { echo "ERRORE: impronta SHA256 diversa dall'ufficiale." >&2; exit 1; }

echo ">>> [3/7] Estraggo i file da modificare..."
for p in isolinux boot/grub md5sum.txt; do
    xorriso -osirrox on -indev base.iso -extract "/$p" "src/$p" >/dev/null 2>&1 || echo "AVVISO: $p non estratto" >&2
done
chmod -R u+w src

echo ">>> [4/7] Elenco dei pacchetti..."
PK="${WORK}/packages.txt"; : > "$PK"
for l in "${LIVE_DIR}"/package-lists/*.list.chroot; do
    grep -v '^[[:space:]]*#' "$l" | grep '[^[:space:]]' >> "$PK" || true
done
# solo per la sessione live o gestiti dall'installatore di Debian
sort -u "$PK" | grep -v -x -e squashfs-tools -e grub-efi-amd64 -e grub-efi-amd64-bin -e efibootmgr -e dosfstools -e gdisk -e parted -e e2fsprogs -e console-setup -e keyboard-configuration > "${PK}.u"
: > "${PK}.ok"
while read -r p; do
    if apt-cache show "$p" >/dev/null 2>&1; then echo "$p" >> "${PK}.ok"
    else echo "AVVISO: pacchetto non trovato, lo salto: $p" >&2; echo "$p" >> "${WORK}/missing-packages.txt"; fi
done < "${PK}.u"
INCLUDE="$(tr '\n' ' ' < "${PK}.ok")"

echo ">>> [5/7] Protezioni e preseed..."
OV="${WORK}/overlay"
mkdir -p "$OV"
cp -a "${LIVE_DIR}/includes.chroot/." "$OV/"
# togli la parte "live" (non serve nel sistema installato)
rm -f "$OV/etc/systemd/system/etern-live.service" "$OV/usr/local/sbin/etern-live-setup" \
      "$OV/etc/sudoers.d/etern-live" "$OV/etc/lightdm/lightdm.conf.d/50-etern.conf" \
      "$OV/usr/local/sbin/etern-installer" "$OV/usr/share/applications/etern-install.desktop" \
      "$OV/usr/share/man/man8/etern-installer.8"
copy_asset() { [ -f "$1" ] && { mkdir -p "$(dirname "$2")"; cp -f "$1" "$2"; } || echo "AVVISO: manca $1" >&2; }
copy_asset "${ASSETS_DIR}/etern-wallpaper.png" "$OV/usr/share/backgrounds/etern/etern-wallpaper.png"
for w in "${ASSETS_DIR}"/wallpapers/*.png; do [ -f "$w" ] && copy_asset "$w" "$OV/usr/share/backgrounds/etern/$(basename "$w")"; done
copy_asset "${ASSETS_DIR}/etern-icon.png" "$OV/usr/share/pixmaps/etern.png"
copy_asset "${ASSETS_DIR}/etern-logo.png" "$OV/usr/share/etern/etern-logo.png"
copy_asset "${ASSETS_DIR}/etern-wordmark.png" "$OV/usr/share/etern/etern-wordmark.png"
copy_asset "${ASSETS_DIR}/etern-boot-animation.mp4" "$OV/usr/share/etern/etern-boot-animation.mp4"
cp "${REPO_DIR}/live/etern-postinstall.sh" "$OV/usr/local/share/etern/etern-postinstall.sh"
chmod 755 "$OV"/usr/local/sbin/etern-* "$OV"/usr/local/bin/etern-* "$OV/usr/local/share/etern/etern-postinstall.sh"
mkdir -p "${WORK}/src/etern"
tar -C "$OV" -czf "${WORK}/src/etern/overlay.tar.gz" .
sed "s|@PACKAGES@|${INCLUDE}|" "${REPO_DIR}/live/preseed.cfg" > "${WORK}/src/etern/preseed.cfg"

echo ">>> [6/7] Marchio Etern nel menu di avvio..."
PRESEED_ARGS="auto=true priority=critical file=/cdrom/etern/preseed.cfg"
for f in $(find src/isolinux src/boot/grub -type f \( -name '*.cfg' -o -name '*.txt' \) 2>/dev/null); do
    sed -i -e 's/Debian GNU\/Linux installer menu/Etern Security OS installer menu/' \
           -e 's/Debian GNU\/Linux/Etern Security OS/g' \
           -e 's/Debian/Etern/g' "$f"
    # le voci di installazione normale usano il preseed Etern
    awk -v args="$PRESEED_ARGS" '
        /vmlinuz/ && / --- / && !/rescue\/enable/ && !/priority=low/ && !/auto=true/ { sub(/ --- /, " " args " --- ") }
        { print }' "$f" > "$f.new" && mv "$f.new" "$f"
done
for s in $(find src/isolinux src/boot/grub -type f -name '*splash*.png' 2>/dev/null); do
    size="$(identify -format '%wx%h' "$s" 2>/dev/null || echo 640x480)"
    convert "${ASSETS_DIR}/etern-wallpaper.png" -resize "${size}^" -gravity center -extent "${size}" "$s" || true
done

# elenco delle impronte (md5sum.txt) aggiornato per i file cambiati/nuovi
( cd src
  find isolinux boot/grub etern -type f | sed 's|^|./|' | while read -r f; do
      grep -v -F " $f" md5sum.txt > md5sum.txt.new 2>/dev/null || true
      mv md5sum.txt.new md5sum.txt
      echo "$(md5sum "$f" | cut -d' ' -f1)  $f" >> md5sum.txt
  done )

echo ">>> [7/7] Costruzione dell'ISO..."
rm -f "${OUTPUT_ISO}"
xorriso -indev base.iso -outdev "${OUTPUT_ISO}" \
    -volid "ETERN_OS" -publisher "Etern Security OS" \
    -boot_image any replay \
    -map src/isolinux /isolinux \
    -map src/boot/grub /boot/grub \
    -map src/md5sum.txt /md5sum.txt \
    -map src/etern /etern \
    -commit
[ -s "${OUTPUT_ISO}" ] || { echo "ERRORE: ISO non creata." >&2; exit 1; }
HASH="$(sha256sum "${OUTPUT_ISO}" | cut -d' ' -f1)"
printf 'SHA256 (%s) = %s\n' "$(basename "${OUTPUT_ISO}")" "${HASH}" > "${OUTPUT_ISO}.sha256"
[ -f "${WORK}/missing-packages.txt" ] && { echo ">>> ATTENZIONE: pacchetti non trovati e saltati:"; sed 's/^/      - /' "${WORK}/missing-packages.txt"; }
echo ">>> FATTO: ${OUTPUT_ISO}"
