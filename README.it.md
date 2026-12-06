<p align="center">
  <img src="assets/etern-logo.png" width="140" alt="Logo di Etern Security OS">
</p>

# Etern Security OS

**Enduring • Defensive • Hardened**

Questa è la radice del repository sorgente di Etern Security OS, un sistema operativo
per la sicurezza. [English](README.md)

Etern Security OS è un sistema operativo installabile basato su
**Debian 13 "trixie"** (amd64), con desktop XFCE, firewall che blocca tutto in ingresso
(`nftables`), AppArmor, registro di audit, cifratura del disco facoltativa (LUKS2) e
strumenti di sicurezza difensiva.

> **Versione 1.0, prima versione.** **Non è ancora mai stato costruito né avviato**:
> la prima costruzione avviene su GitHub Actions. Usalo su un computer di prova o da chiavetta.

## La sicurezza in breve

| Area | Cosa c'è |
| --- | --- |
| Rete | `nftables`: tutto in ingresso bloccato, SSH spento di default (solo chiave, quando lo accendi), `fail2ban` |
| Kernel | ASLR, indirizzi del kernel nascosti, `dmesg`, `ptrace` ed eBPF limitati, opzioni di avvio che azzerano la memoria |
| Accessi | AppArmor, password robuste (`pwquality`), `sudo` con registro, root bloccato, regole `auditd` |
| Disco | Cifratura LUKS2 proposta dall'installatore |
| Controllo | `etern-check` e `aide` ogni notte, `etern-update`, `etern-lockdown` facoltativo |

Cosa è coperto e cosa no è in [`docs/HARDENING.md`](docs/HARDENING.md) (in inglese).

## Cosa c'è nel repository

| Percorso | Contenuto |
| --- | --- |
| `.github` | Workflow CI, modelli per issue e pull request. |
| `assets` | Marchio: logo, scritta, sfondi, icona, animazione di avvio. |
| `docs` | Documentazione di installazione, build, architettura e protezione. |
| `live` | Elenchi dei pacchetti, protezioni (file con la struttura di `/`), `preseed.cfg` e `etern-postinstall.sh`. |
| `release` | Procedura di rilascio e note di versione. |
| `scripts` | `build-etern-iso.sh`, lo script che costruisce l'ISO. |
| `tests` | `check.sh`, controlli rapidi sul repository. |
| `tools` | Script di supporto, es. `verify-iso.sh`. |
| `LICENSE` | Licenza GNU GPL v3. |
| `NOTICE.md` | Software di terzi, marchi e grafica. |

## Provare l'immagine

1. Scarica il file `.iso`: dalla pagina delle [Release](../../releases) arriva come file singolo, pronto all'uso.
   Se invece lo prendi dagli Artifacts del workflow `build-iso`, GitHub lo consegna dentro uno ZIP da estrarre.
   Per controllarlo: `sh tools/verify-iso.sh etern-security-os-1.0-amd64.iso <SHA256>`, con l'impronta presa dalle note della Release.
2. Scrivi l'immagine su una chiavetta USB da almeno 8 GB con [Rufus](https://rufus.ie) in modalità **Immagine DD**. La chiavetta viene cancellata.
3. Avvia in modalità **UEFI** (disattiva Secure Boot se non parte).
4. La sessione live entra da sola: utente `admin`, password `admin` (solo per prova).

L'installer su disco (solo UEFI) **cancella il disco scelto**. Chiede se cifrare il disco e
una password nuova. Vedi [`docs/INSTALL.md`](docs/INSTALL.md).

## Compilazione

L'ISO viene costruita dentro un container Debian 13 dal workflow
[`build-iso`](.github/workflows/build-os.yml). Su un host Debian 13, come root:

```sh
./scripts/build-etern-iso.sh
```

Vedi [`docs/BUILD.md`](docs/BUILD.md) e [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) (in inglese).

## Licenza

Il codice originale e la documentazione di questo repository sono con licenza GNU GPL v3 o successiva
([`LICENSE`](LICENSE)). Debian e gli altri software inclusi mantengono le loro licenze: vedi [`NOTICE.md`](NOTICE.md).
