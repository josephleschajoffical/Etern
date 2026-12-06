# Installare Etern Security OS / Install

L'ISO di Etern è l'ISO ufficiale di installazione di Debian 13 (netinst) con marchio Etern e le protezioni Etern.
File e cartelle originali di Debian (`install.amd`, `pool`, `dists`, `firmware`, `isolinux`, `boot`, `EFI`…) sono rimasti;
è stata aggiunta solo la cartella `etern` (risposte automatiche e protezioni).

1. Scarica l'artifact `etern-security-os-iso` da GitHub (Actions → build-iso) ed estrai lo ZIP.
2. Verifica il file: `sh tools/verify-iso.sh Etern-Security-OS-1.0-amd64.iso`.
3. Scrivi l'`.iso` su una chiavetta USB (almeno 4 GB) con Rufus in modalità **Immagine DD**, oppure con `dd`.
4. Avvia il PC dalla chiavetta (UEFI o BIOS). Secure Boot funziona, perché si usa l'installatore ufficiale.
5. Nel menu scegli **Install** (o **Graphical install**). Serve Internet: l'installatore scarica il desktop XFCE e gli strumenti.
6. Rispondi alle domande: lingua, tastiera, rete, **disco** (scegli "Guidato - usa l'intero disco e imposta LVM cifrato" per cifrare), nome utente e password.
   L'utente usa `sudo`; l'account root è bloccato.
7. Alla fine l'installatore copia le protezioni Etern (firewall, kernel, AppArmor, audit, controlli notturni).
8. Togli la chiavetta e riavvia.

## Dopo l'installazione

- Aggiornare: `sudo etern-update`
- Controllo di sicurezza: `sudo etern-check`
- Attivare SSH (solo con chiave): `sudo etern-enable-ssh`
- Bloccare i moduli del kernel (facoltativo): `sudo etern-lockdown on`
- Scegliere la lingua: `etern-language`

Non è ancora stato provato su un computer.
