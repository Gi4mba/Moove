# Piano: Costruttore e parametri fissi

Data: 2026-12-17 · Repo: Moove · Tag DevLog: `#moove`

## Problema e scopo
Il costruttore istanzia il contratto alla distribuzione e gli dà ciò che serve perché VRF possa operare. Il mint è gratuito per l'utente: il progetto è di marketing per la nuova sede di Moove, e chiedere un altro pagamento dopo la corsa lo renderebbe poco appetibile. Il costo dell'oracolo lo assorbe il wallet aziendale, secondo un piano di spesa fuori perimetro. Il contratto non deve emettere più NFT di quanti la collezione ne permetta.

Punto di partenza dal DevLog: "Costruttore e parametri fissi".

## Entrypoint
La distribuzione del contratto. Il coordinatore VRF esiste già in rete, con le sue tariffe: il contratto ne riceve l'indirizzo. L'abbonamento è generato da un wallet di Moove (in testnet, un wallet dell'utente).

## Moduli coinvolti
- **Coordinatore VRF:** già presente in rete, gestisce costo base e gas fee. Nei test è il finto coordinatore.
- **Wallet di Moove:** crea e possiede l'abbonamento e vi versa solo ETH.
- **Contratto:** è il consumatore dell'abbonamento. Il proprietario è quello già incluso nella base Chainlink.
- **ERC-721 di OpenZeppelin:** gestisce il possesso dei token, non la fornitura massima.
- **Server di Moove:** allega il permesso firmato (ID corsa, indirizzo ricevente). Come il wallet venga raccolto è fuori perimetro.

## Flusso dati
Il costruttore riceve e salva: indirizzo del coordinatore, numero dell'abbonamento, tetto al prezzo del gas, tempo massimo di attesa, fornitura massima, indirizzo che firma i permessi (per ora solo un valore di prova nei test).

Flusso d'uso, nelle task successive: l'utente chiede il mint; il contratto richiede il seme a VRF, che detrae il costo dall'abbonamento; dal seme nasce il token. Il tetto al gas viene inserito nel modulo della richiesta, insieme al pagamento in ETH.

## Cosa non mi è chiaro
- Le differenze tra setup in test e reale. Chiarito: in rete il coordinatore c'è già, con le sue tariffe.
- Quali parametri leghino il seme alle caratteristiche. Rimandato a "Ricezione del numero casuale".

## Soluzione
Un contratto in `src` con il solo costruttore e i parametri fissi, che eredita ERC-721 di OpenZeppelin e la base consumatore di Chainlink. Nessun test dedicato al costruttore; il TDD parte dalle funzioni.

## Decisioni e alternative scartate
- **Mint gratuito, nessun prezzo nel contratto:** un pagamento dopo la corsa renderebbe la campagna poco appetibile. Di conseguenza non esiste rimborso.
- **Proprietario unico di Chainlink, non Ownable di OpenZeppelin:** è già incluso nella base, ed ereditarli insieme non compila.
- **Solo ERC-721 da OpenZeppelin:** la fornitura massima va scritta nel contratto.

- **Indirizzo che firma i permessi nel costruttore (aggiunto il 2026-12-17):** in questa task si salva soltanto, con un valore di prova nei test; la verifica della firma resta in "Permesso firmato e ID corsa monouso".

## Rischi dichiarati e punti da verificare in implementazione
- **Corsia del gas immutabile (limite accettato per l'MVP il 2026-12-17):** se cambiano il coordinatore o le corsie della rete, il contratto continua a inviare il codice vecchio e va distribuito di nuovo. Non protegge da un coordinatore finto.
- **Coordinatore modificabile (accettato il 2026-12-17):** la base Chainlink permette al proprietario di cambiare il coordinatore e non si può sovrascrivere. Un proprietario disonesto potrebbe puntare a un coordinatore finto e scegliere i numeri. Accettato per l'MVP.
- La specifica e la regola 2 di `CLAUDE.md` parlano ancora di prezzo, incasso e rimborso: vanno allineate.
- Il tetto al gas si esprime con il codice di corsia (`keyHash`) della rete, non con un numero in gwei.
- Nome e simbolo (decisi il 2026-12-17): `Moove` e `MOOV`, fissati nel costruttore. Branch di lavoro: `feat/contract`.
- Il proprietario Chainlink è chi distribuisce il contratto.
- Valori scelti il 2026-12-17: fornitura massima 300, tempo massimo 5 minuti (si passano al deploy).
- Rete e indirizzi non sono decisi.

## Rimandati
→ Difese: decidere cosa succede alla scadenza del tempo massimo (messaggio "la rete sta processando un alto traffico, prova più tardi"); il contratto non annulla nulla da solo e va deciso che fine fa l'ID corsa
→ Difese: gestire una risposta dell'oracolo che arrivi dopo il tempo massimo (una richiesta VRF in attesa scade dopo 24 ore)
→ Ricezione del numero casuale: regola che ricava città e mezzo dal seme
→ Mint in due tempi: mint senza pagamento in ETH

## Da valutare
Emerso da specifica e codice, non adottato.

- **Parametri dell'oracolo:** la specifica li affida all'admin; qui tetto al gas e abbonamento sono fissati al costruttore.
- **Indirizzo del wallet di Moove come parametro:** probabilmente non serve al contratto, perché l'abbonamento si gestisce dal wallet stesso.

## Cosa è cambiato nel modello mentale
- **Prima:** i valori di costo e gas andavano configurati come nel test; il prezzo di mint era un parametro; lo standard ERC-721 avrebbe gestito anche la fornitura.
- **Dopo:** il coordinatore è già in rete e gestisce costo base e gas fee; il prezzo è scartato; ERC-721 gestisce solo il possesso; il gas massimo accettabile va nel modulo della richiesta.

## Task
- [x] Costruttore e parametri fissi #moove

Passi interni (senza casella):

**Test**
- Nessun test dedicato al costruttore (scelta del 2026-12-17): meglio testare la logica delle funzioni, nelle task successive, dove il contratto viene distribuito nella preparazione dei test.

**Implementazione**
1. Contratto in `src` che eredita ERC-721 di OpenZeppelin e la base consumatore di Chainlink.
2. Parametri salvati nel costruttore, senza funzioni proprie che li modifichino.
3. Il deploy fallisce se l'indirizzo che firma i permessi, la fornitura massima, il tempo massimo, la corsia del gas o il numero dell'abbonamento sono zero (aggiunto il 2026-12-17).

**Finalizzazione**
- Allineare specifica e `CLAUDE.md` al mint gratuito.
- Completare la voce 2026-W51-01 del DevLog con la scelta del proprietario.
- Documentazione, review, commit.

Criteri di accettazione: compilazione senza errori; i test esistenti restano verdi; nessun prezzo di mint nel contratto; un solo proprietario.
