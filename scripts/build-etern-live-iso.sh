#!/bin/sh
# ==============================================================================
# ETERN SECURITY OS - ISO builder (Debian 13 "trixie", amd64)
#
# Costruisce una ISO live + installer (avvio UEFI e BIOS) con live-build.
# Va eseguito come root su Debian 13 (anche in un container "debian:trixie"
# avviato con --privileged), con rete e almeno 20 GB liberi.
# Legge le immagini da ../assets e la configurazione da ../live.
# Risultato: etern-security-os-1.0-amd64.iso e il file .sha256 nella radice.
# ==============================================================================
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
ASSETS_DIR="${REPO_DIR}/assets"
WORK_DIR="/var/tmp/etern-build"
OUTPUT_ISO="${REPO_DIR}/etern-security-os-1.0-amd64.iso"

if [ "$(id -u)" -ne 0 ]; then
    echo "Errore: eseguire come root." >&2
    exit 1
fi

echo ">>> [1/6] Strumenti di build..."
export DEBIAN_FRONTEND=noninteractive
# Abilita anche contrib e non-free-firmware (firmware dei dispositivi)
for f in /etc/apt/sources.list.d/debian.sources; do
    [ -f "$f" ] && sed -i 's/^Components: .*/Components: main contrib non-free-firmware/' "$f"
done
apt-get update
apt-get install -y --no-install-recommends live-build debootstrap squashfs-tools xorriso \
    mtools dosfstools cpio isolinux syslinux syslinux-common syslinux-utils \
    grub-pc-bin grub-efi-amd64-bin imagemagick ca-certificates

echo ">>> [2/6] Preparazione della configurazione..."
rm -rf "${WORK_DIR}"
mkdir -p "${WORK_DIR}"
cp -a "${REPO_DIR}/live/." "${WORK_DIR}/"
CHROOT_INC="${WORK_DIR}/config/includes.chroot"

copy_asset() {
    if [ -f "$1" ]; then
        mkdir -p "$(dirname "$2")"
        cp -f "$1" "$2"
    else
        echo "AVVISO: file mancante: $1" >&2
    fi
}
copy_asset "${ASSETS_DIR}/etern-wallpaper.png" "${CHROOT_INC}/usr/share/backgrounds/etern/etern-wallpaper.png"
for w in "${ASSETS_DIR}"/wallpapers/*.png; do
    [ -f "$w" ] && copy_asset "$w" "${CHROOT_INC}/usr/share/backgrounds/etern/$(basename "$w")"
done
copy_asset "${ASSETS_DIR}/etern-icon.png" "${CHROOT_INC}/usr/share/pixmaps/etern.png"
copy_asset "${ASSETS_DIR}/etern-logo.png" "${CHROOT_INC}/usr/share/etern/etern-logo.png"
copy_asset "${ASSETS_DIR}/etern-wordmark.png" "${CHROOT_INC}/usr/share/etern/etern-wordmark.png"
copy_asset "${ASSETS_DIR}/etern-boot-animation.mp4" "${CHROOT_INC}/usr/share/etern/etern-boot-animation.mp4"

# Permessi degli strumenti
chmod 755 "${CHROOT_INC}"/usr/local/sbin/etern-* "${CHROOT_INC}"/usr/local/bin/etern-*
chmod 440 "${CHROOT_INC}"/etc/sudoers.d/etern "${CHROOT_INC}"/etc/sudoers.d/etern-live
chmod 755 "${WORK_DIR}"/config/hooks/live/*.hook.chroot "${WORK_DIR}"/config/hooks/normal/*.hook.binary 2>/dev/null || true
chmod 755 "${WORK_DIR}"/config/hooks/binary/*.hook.binary 2>/dev/null || true
mkdir -p "${WORK_DIR}/config/includes.binary/etern" "${WORK_DIR}/config/includes.binary/boot/grub" "${WORK_DIR}/config/includes.binary/isolinux"
cp -f "${ASSETS_DIR}/etern-splash-800x600.png" "${WORK_DIR}/config/includes.binary/boot/grub/splash.png"
cp -f "${ASSETS_DIR}/etern-splash-800x600.png" "${WORK_DIR}/config/includes.binary/isolinux/splash.png"
cp -f "${ASSETS_DIR}/etern-boot-bg.png" "${WORK_DIR}/config/includes.binary/etern/etern-bg.png"
cp -f "${ASSETS_DIR}/etern-logo.png" "${WORK_DIR}/config/includes.binary/etern/etern-logo.png"

# Un pacchetto che non esiste (o non e' nell'archivio) NON ferma la build
echo ">>> [3/6] Controllo dei pacchetti..."
for l in "${WORK_DIR}"/config/package-lists/*.list.chroot; do
    : > "${l}.ok"
    grep -v '^[[:space:]]*#' "$l" | grep '[^[:space:]]' | while read -r p; do
        if apt-cache show "$p" >/dev/null 2>&1; then
            echo "$p" >> "${l}.ok"
        else
            echo "AVVISO: pacchetto non trovato, lo salto: $p" >&2
            echo "$p" >> "${WORK_DIR}/missing-packages.txt"
        fi
    done
    mv -f "${l}.ok" "$l"
done

echo ">>> [4/6] Configurazione di live-build..."
cd "${WORK_DIR}"
lb config \
    --distribution trixie \
    --architecture amd64 \
    --archive-areas "main contrib non-free-firmware" \
    --binary-image iso-hybrid \
    --bootloaders "syslinux,grub-efi" \
    --debian-installer live \
    --system live \
    --linux-flavours amd64 \
    --iso-application "Etern Security OS" \
    --iso-publisher "Etern Security OS" \
    --iso-volume "ETERN_OS" \
    --image-name "etern-security-os" \
    --bootappend-live "boot=live components quiet splash hostname=etern username=admin noxautologin locales=it_IT.UTF-8 keyboard-layouts=it keyboard-model=pc105 timezone=Europe/Rome utc=no apparmor=1 security=apparmor slab_nomerge init_on_alloc=1 init_on_free=1 page_alloc.shuffle=1 randomize_kstack_offset=on vsyscall=none debugfs=off" \
    --memtest none \
    --win32-loader false \
    --apt-recommends false \
    --security true \
    --updates true \
    --cache false

# Menu di avvio con il marchio Etern (se qualcosa non va, la build continua)
if [ -d /usr/share/live/build/bootloaders ]; then
    cp -a /usr/share/live/build/bootloaders/. config/bootloaders/ 2>/dev/null || true
    # i nostri splash.png hanno la precedenza su quelli del sistema
    for d in isolinux grub-pc grub-efi; do
        [ -f "${REPO_DIR}/live/config/bootloaders/$d/splash.png" ] && \
            mkdir -p "config/bootloaders/$d" && \
            cp -f "${REPO_DIR}/live/config/bootloaders/$d/splash.png" "config/bootloaders/$d/splash.png"
    done
    find config/bootloaders -type f \( -name '*.cfg' -o -name '*.in' \) -exec \
        sed -i 's/Debian GNU\/Linux/Etern Security OS/g; s/Debian Live/Etern Security OS/g; s/Debian/Etern/g' {} + 2>/dev/null || true
fi

echo ">>> [5/6] Costruzione dell'ISO (molto lunga)..."
lb build 2>&1 | tee "${WORK_DIR}/build.log"

echo ">>> [6/6] Risultato..."
BUILT="$(ls "${WORK_DIR}"/*.iso 2>/dev/null | head -1)"
if [ -z "${BUILT}" ]; then
    echo "ERRORE: ISO non trovata." >&2
    exit 1
fi
mv -f "${BUILT}" "${OUTPUT_ISO}"
HASH="$(sha256sum "${OUTPUT_ISO}" | cut -d' ' -f1)"
printf 'SHA256 (%s) = %s\n' "$(basename "${OUTPUT_ISO}")" "${HASH}" > "${OUTPUT_ISO}.sha256"

if [ -f "${WORK_DIR}/missing-packages.txt" ]; then
    echo ">>> ATTENZIONE: pacchetti NON installati (non trovati nell'archivio):"
    sed 's/^/      - /' "${WORK_DIR}/missing-packages.txt"
fi
echo ">>> FATTO: ${OUTPUT_ISO}"
echo ">>> Ricorda: admin/admin e' solo per la sessione live di prova."
