# Piano: ERC-721, nome collezione, metadati, trasferimenti

Data: 2026-12-24 · Repo: Moove · Tag DevLog: `#moove`

## Problema e scopo
ERC-721 è il cuore della richiesta di progetto: il contratto la eredita dalla libreria OpenZeppelin e con essa gestisce nome della collezione, metadati e trasferimenti dei token. Chi guarda un token deve poter arrivare alla sua città, al tipo di mezzo e ad alcune informazioni sulla città.

Punto di partenza dal DevLog: "ERC-721: nome collezione, metadati, trasferimenti".

## Entrypoint
In questa task non ci sono ancora né permesso firmato né VRF. La creazione del token parte dal test, attraverso un contratto di test che eredita da `MooveContract`. Sul contratto distribuito nessuno può avviarla.

## Moduli coinvolti
- **ERC-721 di OpenZeppelin:** registra il proprietario di ogni token e aggiorna il registro nei trasferimenti. Non gestisce la fornitura massima.
- **`MooveContract`:** crea il token con ID progressivo, salva città e mezzo per ID, restituisce l'indirizzo dei metadati. Non ha un indirizzo minter.
- **Contratto di test:** figlio di `MooveContract`, rende richiamabile la creazione solo nei test.
- **IPFS (caricamento con Filebase):** ospita immagini e file JSON. Il contratto non li legge.
- **Portafoglio di chi guarda:** riceve l'indirizzo da `tokenURI()`, apre il JSON e mostra l'immagine.
- **Repository:** può tenere gli originali di immagini e JSON, da cui fare il caricamento.

## Flusso dati
1. Il test passa città e mezzo alla creazione.
2. Il contratto assegna l'ID progressivo, identifica il destinatario con `_safeMint()`, salva città e mezzo per quell'ID e restituisce l'ID.
3. Chi guarda il token chiama `tokenURI()` con l'ID: è una lettura, non modifica nulla.
4. Il contratto compone l'indirizzo `ipfs://` del file JSON di quella variante.
5. Il portafoglio apre il JSON e da lì l'immagine: mezzo in primo piano, città sullo sfondo. Le informazioni sulla città non cambiano in base al mezzo, l'immagine sì.

Cosa non deve succedere: un token creato senza permesso firmato sul contratto distribuito; un token che cambia città o informazioni dopo la creazione.

## Cosa non mi è chiaro
- Se su IPFS vanno solo le immagini. Chiarito: vanno immagini e file JSON, perché `tokenURI()` restituisce l'indirizzo della scheda JSON, che a sua volta indica l'immagine.
- Da dove `tokenURI()` prende città e mezzo. Chiarito: dai valori salvati per ID alla creazione.

## Soluzione
I metadati sono file distribuiti (immagini e JSON) reperibili da IPFS; l'indirizzo `ipfs://` è fissato nel costruttore. Ogni variante punta a un'immagine a sé. La creazione sta in `MooveContract` ed è richiamabile nei test da un contratto mock che lo eredita, per non lasciare vulnerabilità alla distribuzione.

## Decisioni e alternative scartate
- **Contratto mock figlio di `MooveContract`, non un indirizzo minter:** un minter creerebbe token senza il permesso firmato, e nei test avrebbe una logica diversa dal comportamento atteso in produzione.
- **Metadati esterni su IPFS, non percorsi locali del repository:** la blockchain e il portafoglio non raggiungono le cartelle del computer.
- **Indirizzo dei metadati fissato nel costruttore, senza possibilità di modifica:** il token non deve cambiare dopo il mint.
- **Nessuna lista `address => ids[]`:** sarebbe un secondo registro da aggiornare a ogni trasferimento; il proprietario lo tiene già ERC-721.
- **Nessuna rarità:** città e mezzo con probabilità uguali.

## Rischi dichiarati e punti da verificare in implementazione
- Deciso il 2026-12-24: i mezzi sono tre, bicicletta, auto e scooter (30 schede JSON e 30 immagini), al posto dei quattro della specifica. La specifica va allineata.
- I file vanno caricati su IPFS prima della distribuzione: l'indirizzo non si può correggere dopo.
- Deciso il 2026-12-24: città e mezzo sono elenchi chiusi di nomi (enum).
- Deciso il 2026-12-24: gli ID partono da 1; lo 0 resta un valore di controllo, da rifiutare con un errore.
- Dove si controlla che non si crei oltre la fornitura massima.
- Deciso il 2026-12-24: i file hanno nomi leggibili, per esempio `london-car.json`; il contratto converte città e mezzo in testo. Le immagini di Washington si chiamano `washington-*`, non `washingtondc-*`.
- Filebase: piano gratuito dichiarato di 5 GB e 500 file, da ricontrollare al caricamento.

## Rimandati
→ Ricezione del numero casuale: usare la stessa creazione di questa task, con città e mezzo ricavati dal seme
→ Funzioni view di verifica della randomicità: la vista del token mostra anche il seme

## Da valutare
Emerso da specifica e codice, non adottato.

- **Token inesistente:** cosa risponde `tokenURI()` per un ID mai creato.
- **Indirizzo dei metadati vuoto:** il costruttore oggi rifiuta i parametri a zero; valutare se rifiutare anche un indirizzo vuoto.
- **Informazioni sulla città:** la specifica non le prevede; da aggiungere in fase di allineamento.

## Cosa è cambiato nel modello mentale
- **Prima:** il mint partiva dopo il VRF e riceveva il seme dal chiamante; ERC-721 gestiva anche la fornitura; `permitSigner` chiamava la creazione.
- **Dopo:** i metadati sono file su IPFS e il contratto ne conosce solo l'indirizzo; la creazione in questa task si prova con un contratto figlio; `permitSigner` firma ma non chiama; il trasferimento lo gestisce ERC-721.

## Task
- [x] ERC-721: nome collezione, metadati, trasferimenti #moove

Passi interni (senza casella):

**Test (scritti prima dell'implementazione; comportamenti e ordine si scelgono all'apertura della task)**
- Nome e simbolo della collezione.
- Il contratto di test crea un token: ID progressivo restituito, destinatario proprietario.
- `tokenURI()` restituisce l'indirizzo della scheda giusta per città e mezzo di quell'ID.
- Il trasferimento cambia il proprietario e non cambia la scheda.

**Implementazione**
1. Creazione del token in `MooveContract`, non richiamabile sul contratto distribuito, con ID progressivo.
2. Città e mezzo salvati per ID.
3. Indirizzo dei metadati ricevuto dal costruttore, senza funzioni che lo modifichino.
4. `tokenURI()` che compone l'indirizzo `ipfs://` della variante.
5. Contratto mock di test figlio di `MooveContract`.
6. Immagini e schede JSON (generate con uno script) e caricamento su IPFS.

**Finalizzazione**
- Allineare la specifica: metadati su IPFS, informazioni sulla città.
- Documentazione, review, commit.

Criteri di accettazione: compilazione senza errori; test esistenti e nuovi verdi; nessun indirizzo minter e nessuna creazione pubblica sul contratto distribuito; indirizzo dei metadati non modificabile.

## Indirizzi IPFS
Caricati su Filebase e verificati il 2026-12-25 (30 immagini, 30 schede JSON).

- Base da passare al costruttore: `ipfs://bafybeidjtosas2yw5t7p4eyvs4fzkkbg66fcrpdw2rocut4idgzxyjfofi/`
- Cartella delle immagini, citata dentro le schede: `ipfs://bafybeia6xd4f53rey2uxi5ollxw3nxn3eltibgwdrrqp5vbda2e3bllbqm/`
