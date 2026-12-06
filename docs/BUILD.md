# Compilare l'ISO / Build

La build avviene su GitHub Actions (workflow `build-iso`, file `.github/workflows/build-os.yml`) dentro un container `debian:trixie`.
Parte a ogni push su `main` o da **Actions → build-iso → Run workflow**.

Lo script `scripts/build-etern-iso.sh` parte dall'**ISO ufficiale di Debian 13 (netinst)**:

1. scarica l'ISO e l'elenco `SHA256SUMS` da cdimage.debian.org e controlla l'impronta SHA256;
2. controlla gli elenchi dei pacchetti (`live/config/package-lists`): un pacchetto che non esiste viene saltato con un avviso;
3. prepara le protezioni (`live/config/includes.chroot`) in un archivio, il file `preseed.cfg` e `etern-postinstall.sh`;
4. cambia nel menu di avvio (isolinux e GRUB) il nome e lo sfondo, e fa usare il preseed Etern alle voci di installazione;
5. con `xorriso` crea la nuova ISO **mantenendo tutti i file e le cartelle originali**, aggiungendo solo la cartella `etern`; nome del volume `ETERN_OS`;
6. salva `Etern-Security-OS-1.0-amd64.iso` e il file `.sha256` (formato `SHA256 (nome) = hash`).

Non è ancora mai stata eseguita: tempi e dimensione dell'ISO non sono misurati. Sono richieste rete e circa 2 GB liberi.

Su un host Debian 13, come root: `./scripts/build-etern-iso.sh`.

La verifica della firma GPG dell'ISO non è fatta: si controlla solo l'impronta SHA256 scaricata dal sito ufficiale.

## Versione "live" (facoltativa)

`scripts/build-etern-live-iso.sh` costruisce con `live-build` un'ISO live (si prova dalla chiavetta senza installare, utente `admin`/`admin`).
Non è usata dal workflow.

## Kernel proprio (facoltativo)

Il workflow `build-kernel` compila il kernel Linux di Debian 13 con le opzioni di sicurezza di `kernel/etern-hardening.config`
e produce i pacchetti `.deb` (artifact `etern-kernel`). Non è inserito nell'ISO. Non è mai stato eseguito.
