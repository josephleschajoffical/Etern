# Changelog

Formato basato su [Keep a Changelog](https://keepachangelog.com/it/1.1.0/).

## [1.0] – Prima versione

### Aggiunto
- Base **Debian 13 "trixie"** amd64: ISO ufficiale di installazione di Debian personalizzata (file e cartelle originali mantenuti, in più la cartella `etern`), costruita su GitHub Actions
- Desktop XFCE installato dall'installatore ufficiale; root bloccato, l'utente usa `sudo`
- Cifratura del disco tramite l'installatore Debian («LVM cifrato»); Secure Boot compatibile
- Firewall **`nftables`**: tutto in ingresso bloccato, SSH spento di default (`sudo etern-enable-ssh`, solo chiave), `fail2ban`
- Protezioni del kernel (`sysctl`), parametri di avvio (`init_on_alloc`, `init_on_free`, `slab_nomerge`…), AppArmor, `auditd` con regole, password robuste (`pwquality`), root bloccato
- Moduli e protocolli poco usati disattivati (`dccp`, `sctp`, FireWire, Thunderbolt…)
- `sudo etern-update`: aggiorna il sistema e controlla le vulnerabilità (`debsecan`); aggiornamenti di sicurezza automatici
- `sudo etern-check` (anche ogni notte) e controllo dei file con **AIDE** (`etern-integrity`, ogni notte)
- `sudo etern-lockdown`: blocco facoltativo del caricamento dei moduli del kernel
- **Oltre 100 lingue**: `etern-language` (menu Impostazioni → Lingua / Language) sceglie lingua e tastiera
- Strumenti di sicurezza: `nmap`, `tcpdump`, `lynis`, `rkhunter`, `chkrootkit`, `clamav`, `keepassxc`
- Marchio: logo (scudo con la E), scritta, sfondi 4K, icona, animazione di avvio e schermata Plymouth
- Documentazione (`docs/`), `release/`, `tests/check.sh`, `tools/verify-iso.sh`
- Licenza GNU GPL v3 per il codice originale
