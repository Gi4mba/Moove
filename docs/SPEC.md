# Specifica: collezione NFT Moove

## 1. Problema e scopo

Moove, servizio di micro mobilità condivisa, vuole un sistema di fedeltà basato su una collezione limitata di NFT, ciascuno associato a una città in cui opera. Gli utenti collezionano le città scambiandosi i token; la collezione serve anche a far conoscere le sedi della società.

Il perimetro del progetto è la logica del contratto. Il server di Moove, il sistema di ricompense, gli eventi locali e le informazioni sulla posizione sono fuori perimetro e restano server-side.

## 2. Entrypoint

L'utente, a fine corsa, chiama il mint allegando un permesso firmato dal "server di Moove", cioè un indirizzo autorizzatore fissato nel costruttore. Il permesso contiene ID corsa e wallet ricevente. Il mint è gratuito per l'utente: la chiamata non richiede pagamenti. Nei test il server è simulato da una chiave di test. In futuro la firma verrà prodotta dal server al termine della corsa.

## 3. Moduli coinvolti

| Parte | Cosa fa | Cosa non fa |
|---|---|---|
| Utente | minta e scambia i token | non modifica i tratti |
| Contratto | interfaccia ERC-721, mint gratuito, fornitura massima, verifica del permesso, richiesta e ricezione del numero casuale, esposizione dei dati di verifica della randomicità | non è un marketplace |
| Admin (Moove) | deploy, pausa del mint, parametri dell'oracolo | non blocca i trasferimenti |
| Chainlink VRF | fornisce il numero casuale, pagato da Moove tramite un conto finanziato separato | |

## 4. Flusso dati

Il mint avviene in due tempi.

1. Il contratto verifica il permesso e che l'ID corsa non sia già stato usato, poi richiede il numero casuale.
2. L'oracolo risponde; il contratto salva il seme, ricava città e tipo di mezzo con probabilità uguali e crea il token.

Per ogni richiesta il contratto conserva ID della richiesta all'oracolo, seme ricevuto e stato (in attesa, completata; l'esito alla scadenza del tempo massimo è da definire).

Vincoli: un solo NFT per chiamata, un ID corsa usabile una sola volta, token non modificabile dopo il mint, fornitura massima mai superata.

## 5. Cosa non è chiaro

- Parametri esatti del conto che finanzia l'oracolo.
- Rete e indirizzi da usare.

## 6. Soluzione

Foundry, OpenZeppelin e Chainlink VRF, sviluppo in TDD con un finto oracolo nei test.

### Tratti

Una sola richiesta all'oracolo per token. Dal seme e dall'ID del token si ricavano:

- **Città** (tratto da collezione), probabilità uguali: Roma, Parigi, Madrid, Berlino, Londra, Lisbona, Vienna, Amsterdam, Tokyo, Washington D.C.
- **Tipo di mezzo** (tratto visivo), probabilità uguali: bicicletta, auto, scooter.

Città e mezzo sono elenchi chiusi. Il contratto li salva per ID del token. Gli ID partono da 1; lo 0 non indica nessun token.

### Metadati

I metadati sono file esterni su IPFS: un file JSON e un'immagine per ogni combinazione di città e mezzo (30 varianti). Il JSON indica l'immagine e riporta alcune informazioni sulla città, uguali per tutti i mezzi.

L'indirizzo di base `ipfs://` è fissato nel costruttore, non può essere vuoto, termina con `/` e non si può modificare. I file vanno quindi caricati prima del deploy.

L'indirizzo di un token si compone da base, città e mezzo, per esempio `london-car.json`. Washington D.C. si scrive `washington`.

### Visualizzazione

Funzioni view per nome e simbolo della collezione (`Moove`, `MOOV`), per città e mezzo di un token e per l'indirizzo dei suoi metadati (`tokenURI`). Per un ID inesistente `tokenURI` fallisce.

### Verifica della randomicità

La prova crittografica è verificata dal coordinatore Chainlink. Il contratto la rende ispezionabile con funzioni view:

- dato un token: ID della richiesta, seme e stato della richiesta;
- dato un ID di richiesta: stato e token collegato, se esiste;
- dati seme e ID token: ricalcolo di città e tipo di mezzo.

L'ID della richiesta permette di cercare la risposta dell'oracolo sulla blockchain e di verificare lì la prova.

Test attesi: il ricalcolo coincide con i tratti del token; le viste restituiscono lo stato corretto nei tre casi.

### Difese per condizioni di rete avverse

- Tetto al prezzo del gas nella configurazione della richiesta.
- Pausa del mint da parte dell'admin; i trasferimenti restano sempre liberi.
- Tempo massimo di attesa, fissato nel costruttore: se l'oracolo non risponde in tempo, l'utente è invitato a riprovare più tardi. Il mint è gratuito, quindi non c'è rimborso.

## Decisioni e alternative scartate

- **Città casuale e non legata alla corsa**, per stimolare gli scambi e far conoscere le sedi.
- **Nessun tier di rarità:** nessuna logica del contratto lo userebbe. Chi gestisce le ricompense può ricavare una rarità off-chain dal seme.
- **Mint gratuito:** la collezione è un'iniziativa di marketing e un pagamento dopo la corsa la renderebbe poco appetibile. Il costo dell'oracolo lo assorbe Moove.
- **Permesso firmato** e non mint riservato al server: il mint lo chiama l'utente allegando il permesso.
- **Oracolo pagato da Moove** tramite conto finanziato separato: il contratto non custodisce LINK. Scartato il finanziamento diretto del contratto.
- **Prova verificata dal coordinatore**, non ripetuta nel contratto.
- **Nessun backend** (e quindi nessun Nest): fuori perimetro.
- **Metadati esterni su IPFS**, non costruiti nel contratto. L'indirizzo è immutabile, così un token non cambia dopo il mint.
- **Nessuna lista dei token per proprietario:** il registro dei proprietari lo tiene già ERC-721.

## Rischi dichiarati

- La vendita sui mercati secondari non è impedibile: lo standard ERC-721 non la distingue dallo scambio. È fuori progetto.
- Il costo dell'oracolo varia con la rete: mitigato dalle difese sopra.

## Da valutare (non adottato)

- La fornitura si conta alla richiesta o all'arrivo del numero casuale.
- Permesso firmato vincolato a rete e contratto, contro il riuso altrove.

## Cosa è cambiato nel modello mentale

- **Prima:** oracolo forse servito da un backend, LINK forse custodito dal contratto, tratti e città non definiti.
- **Dopo:** nessun backend per l'oracolo, finanziamento esterno, città come tratto casuale da collezionare che stimola gli scambi, difese per l'utente contro le condizioni di rete avverse.

## Scomposizione in task

- Setup di Foundry, dipendenze e finto oracolo
- Costruttore e parametri fissi
- ERC-721: nome collezione, metadati, trasferimenti
- Permesso firmato e ID corsa monouso
- Mint in due tempi: pagamento e richiesta
- Ricezione del numero casuale: seme, città, mezzo, fornitura massima
- Funzioni view di verifica della randomicità
- Difese: tetto gas, pausa, scadenza dopo il tempo massimo
- Revisione di sicurezza
- Documentazione e finalizzazione
