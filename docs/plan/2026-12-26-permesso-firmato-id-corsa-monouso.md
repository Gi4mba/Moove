# Piano: Permesso firmato e ID corsa monouso

Data: 2026-12-26 · Repo: Moove · Tag DevLog: `#moove`

## Problema e scopo
Il permesso firmato è un lasciapassare emesso da `permitSigner`, un indirizzo di Moove. Serve a gestire le richieste fraudolente: solo chi ha davvero terminato una corsa può generare un NFT. L'ID corsa, generato dal backend di Moove (fuori perimetro), è un'ulteriore garanzia.

Punto di partenza dal DevLog: "Permesso firmato e ID corsa monouso".

## Entrypoint
L'utente, a fine corsa, chiama il mint allegando il permesso. `permitSigner` firma ma non chiama il contratto e non invia transazioni.

## Moduli coinvolti
- **Server di Moove (fuori perimetro):** genera l'ID corsa e firma il permesso a corsa conclusa.
- **Utente:** porta il permesso e chiama il contratto. Non può modificarne il contenuto senza invalidare la firma.
- **Contratto:** verifica la firma e il chiamante, ricorda gli ID corsa già usati. Non può sapere se una corsa è terminata.
- **VRF:** non riceve richieste finché il permesso non è verificato.

## Flusso dati
1. Il server firma un messaggio che contiene il wallet ricevente, l'ID corsa, la rete e l'indirizzo del contratto.
2. L'utente chiama il mint e allega il permesso.
3. Il contratto verifica che la firma sia di `permitSigner` e che il chiamante sia il ricevente scritto nel messaggio.
4. Il contratto controlla che l'ID corsa non sia già stato usato.
5. Quando la richiesta è accettata, segna l'ID corsa come usato, prima che VRF risponda.

Cosa non deve succedere: un token senza permesso valido o senza ID corsa; due token dalla stessa corsa.

## Cosa non mi è chiaro
- Come si inserisce il signer nel flusso. Chiarito: firma fuori dalla blockchain, il contratto ricava chi ha firmato e lo confronta con l'indirizzo salvato.
- Cosa inserisce l'ID corsa nel contratto. Chiarito: arriva con la chiamata dell'utente e vale solo se è dentro il messaggio firmato.

## Soluzione
Permesso firmato con ricevente e ID corsa, verificato dal contratto, più un registro degli ID corsa usati (chiave: il solo ID corsa). La firma garantisce l'autore; l'hash è solo l'impronta del messaggio.

## Decisioni e alternative scartate
- **Firma invece dell'indirizzo del signer come parametro:** l'indirizzo è pubblico e non prova nulla.
- **Ricevente dentro il messaggio:** altrimenti un altro utente potrebbe usare un permesso copiato.
- **ID corsa dentro il messaggio:** altrimenti lo stesso permesso genererebbe NFT senza limite cambiando l'ID.
- **Registro per ID corsa, non per indirizzo:** vieterebbe la seconda corsa dello stesso utente.
- **Messaggio legato a rete e contratto (adottato il 2026-12-28, in chiusura):** altrimenti lo stesso permesso vale su un altro deploy con lo stesso firmatario, che ha un registro suo. Lo standard di riferimento è EIP-712.
- **Registro per ID corsa, non per messaggio né per coppia messaggio e ID:** due permessi diversi per la stessa corsa produrrebbero due token.

## Rischi dichiarati e punti da verificare in implementazione
- Il contratto si fida del server: se firma prima della fine della corsa, il contratto non se ne accorge.
- Funzione dedicata o modificatore per la verifica: da decidere in implementazione.
- La richiesta a VRF appartiene a "Mint in due tempi": va deciso come rendere provabile la verifica in questa task.
- Nei test il server è simulato da una chiave di prova.

## Da valutare
Emerso da specifica e codice, non adottato.

- **ID corsa dopo il tempo massimo:** la sorte di un ID consumato senza risposta è rimandata a "Difese".

## Cosa è cambiato nel modello mentale
- **Prima:** il contratto avviava il flusso; il signer era un controllo o una whitelist; verifica, seme e creazione in un'unica operazione.
- **Dopo:** il mint lo chiama l'utente; il signer firma un messaggio con ricevente e ID corsa; il contratto verifica la firma e ricorda gli ID usati; la creazione avviene dopo, alla risposta di VRF.

## Task
- [x] Permesso firmato e ID corsa monouso #moove

Passi interni (senza casella):

**Test (scritti prima dell'implementazione; ordine scelto il 2026-12-26: permesso valido, rifiuti di firma e chiamante, poi ID corsa)**
- Un permesso valido, usato dal ricevente, è accettato.
- Un permesso mancante o firmato da un indirizzo diverso è rifiutato.
- Un chiamante diverso dal ricevente è rifiutato.
- Un ID corsa diverso da quello firmato è rifiutato.
- Un ID corsa già usato è rifiutato, anche con un permesso diverso.
- Lo stesso utente può usare il permesso di una seconda corsa.
- Un permesso emesso per un altro contratto o per un'altra rete è rifiutato.

**Implementazione**
1. Verifica della firma di `permitSigner` su ricevente, ID corsa, rete e contratto.
2. Controllo che il chiamante sia il ricevente.
3. Registro degli ID corsa usati, aggiornato all'accettazione della richiesta.

**Finalizzazione**
- Documentazione, review, commit.

Criteri di accettazione: compilazione senza errori; test esistenti e nuovi verdi; nessun token e nessuna richiesta senza permesso valido; ogni ID corsa usabile una sola volta.
