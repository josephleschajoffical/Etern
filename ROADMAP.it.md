# Roadmap

Una voce è spuntata solo quando è fatta e verificata. [English](ROADMAP.md)

## Fase 0 – Fondamenta
- [x] Nome, logo, scritta, sfondi 4K, icona e animazione di avvio
- [x] Licenza (GNU GPL v3) per il codice originale
- [x] Base: Debian 13 "trixie", amd64
- [x] Desktop: XFCE

## Fase 1 – Una base che si avvia
- [x] Script di build che produce un'ISO con live-build (automatico su GitHub Actions)
- [ ] Prima costruzione riuscita
- [ ] Si avvia in una macchina virtuale (UEFI e BIOS)
- [ ] Si avvia su un computer vero da chiavetta USB
- [ ] Utente predefinito e primo avvio documentati

## Fase 2 – Desktop e marchio
- [ ] Desktop configurato e verificato all'avvio
- [ ] Sfondo, icona, schermata di avvio e animazione visibili nel sistema in funzione
- [ ] Menu di avvio con il marchio

## Fase 3 – Installazione su disco
- [ ] Installazione guidata su disco fisico (UEFI), provata, con e senza cifratura
- [ ] Provata su almeno due computer veri
- [x] Scelta della lingua dell'interfaccia (`etern-language`, oltre 100 lingue)

## Fase 4 – Protezione
- [x] Firewall che blocca tutto in ingresso, AppArmor, auditd, protezioni `sysctl`
- [ ] Ogni protezione verificata su un sistema in funzione
- [ ] Verifica di Secure Boot su un computer vero

## Futuro
- Firefox e i servizi di rete in ambienti isolati (per esempio `firejail` o `bubblewrap`)
- Altre opzioni di protezione del kernel e più profili AppArmor
