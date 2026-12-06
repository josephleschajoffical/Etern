#!/bin/sh
# Etern Security OS - passi finali dopo l'installazione di Debian.
# (eseguito una volta, dentro il sistema appena installato)
chmod 440 /etc/sudoers.d/etern 2>/dev/null
chmod 600 /etc/audit/rules.d/etern.rules 2>/dev/null
chmod 755 /usr/local/sbin/etern-* /usr/local/bin/etern-* 2>/dev/null
for s in nftables auditd apparmor fail2ban unattended-upgrades etern-check.timer etern-integrity.timer; do
    systemctl enable "$s" 2>/dev/null || echo "avviso: impossibile attivare $s"
done
# SSH spento di default (si attiva con: sudo etern-enable-ssh)
systemctl disable ssh.service 2>/dev/null || true
for s in cups cups-browsed avahi-daemon ModemManager; do
    systemctl disable "$s" 2>/dev/null || true
    systemctl mask "$s" 2>/dev/null || true
done
sed -i 's/^UMASK.*/UMASK           027/' /etc/login.defs 2>/dev/null
sed -i --follow-symlinks 's/^PRETTY_NAME=.*/PRETTY_NAME="Etern Security OS 1.0 (basato su Debian GNU\/Linux 13)"/' /etc/os-release 2>/dev/null
echo "Etern Security OS 1.0" > /etc/etern-release
printf 'Etern Security OS 1.0 \\n \\l\n\n' > /etc/issue
echo "Etern Security OS 1.0" > /etc/issue.net
# schermata di avvio animata Etern
if [ -f /usr/share/plymouth/themes/etern/etern.plymouth ]; then
    plymouth-set-default-theme etern 2>/dev/null
fi
update-grub 2>/dev/null
update-initramfs -u -k all 2>/dev/null
exit 0
