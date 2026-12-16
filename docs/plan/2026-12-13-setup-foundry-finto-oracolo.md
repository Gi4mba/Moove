# Piano: Setup di Foundry, dipendenze e finto oracolo

Data: 2026-12-13 · Repo: Moove · Tag DevLog: `#moove`

## Problema e scopo
Preparare l'ambiente di sviluppo Solidity con Foundry, con versioni fissate per evitare conflitti con il computer principale. A fine task devono funzionare due cose: la compilazione con `forge` con le librerie installate e un finto oracolo VRF disponibile nei test.

Punto di partenza dell'utente: "Setup di Foundry, dipendenze e finto oracolo".

## Entrypoint
Installazione degli strumenti Foundry, poi creazione della configurazione del compilatore, poi aggiunta delle sole librerie che servono. Subito dopo, per il TDD, i test di ricezione del numero casuale.

## Moduli coinvolti
- **Foundry (`forge`):** compila e lancia i test. Non scarica l'intero listino delle dipendenze: solo quelle richieste.
- **OpenZeppelin:** fornisce ERC-721 e Ownable.
- **Finto oracolo VRF:** imita il coordinatore. Nei test decido io quale numero consegnare e quando.
- **Contratto di prova (solo nei test):** chiede un numero casuale, ricorda l'ID della richiesta e accetta la consegna solo dal coordinatore e solo per un ID noto. Non è codice di produzione.
- **VS Code:** editor di lavoro.

## Flusso dati
1. Il contratto di prova chiede un numero casuale e riceve l'ID della richiesta.
2. Il finto oracolo richiama il contratto passando l'ID e un numero scelto dal test.
3. Il contratto associa il numero a quell'ID.

Cosa non deve succedere: una consegna per un ID mai richiesto, o da un chiamante che non è il coordinatore, non deve essere accettata. In questo modo nessun seme arriva senza una richiesta e non nasce nessun NFT a caso.

## Cosa non mi è chiaro
Come VRF trasmetta i dati al contratto. Chiarito durante la review: VRF non manda JSON, richiama il contratto passando l'ID della richiesta e una lista di numeri casuali.

## Soluzione
Un contratto di prova nella cartella dei test, usato come banco di prova per il collegamento tra compilatore, librerie, finto oracolo e consegna del numero. Il prodotto (NFT, città, mezzo) non fa parte di questa task. Il compilatore è bloccato alla versione scelta dall'utente nel pragma e nella configurazione di Foundry, che devono coincidere.

## Decisioni e alternative scartate
- **Contratto di prova nei test e non contratto vero in `src`:** il contratto vero non ha ancora le funzioni di richiesta e ricezione, che appartengono alla task "Mint in due tempi" e successive.
- **Fissare il compilatore con il pragma 0.8.39:** scelta dell'utente per evitare conflitti di versione.
- **Pagamento del coordinatore solo in valuta nativa (ETH):** niente LINK, un solo percorso di finanziamento e di richiesta, più semplice su testnet.
- **Tre test, non uno:** ID sconosciuto rifiutato, chiamante diverso dal coordinatore rifiutato, flusso di richiesta e consegna funzionante.
- **VRF versione 2.5, non la 2:** scelta dell'utente, perché la 2 dovrebbe essere deprecata. Il finto oracolo e la base per ricevere il numero casuale sono quindi quelli della 2.5.

## Verificato il 2026-12-13 (aggiornamento del piano)
- Il compilatore 0.8.39 esiste (elenco ufficiale: ultima 0.8.x è la 0.8.39, esiste anche la 0.9.0). Foundry 1.8.3, già installato sul PC, lo scarica e compila con esso.
- Compatibilità del pragma: OpenZeppelin v5.7.0 richiede ^0.8.24 (ERC-721) e ^0.8.20 (Ownable); Chainlink 1.3.0 richiede ^0.8.4 (base per ricevere il numero casuale 2.5) e ^0.8.19 (finto coordinatore 2.5). Tutti compatibili con 0.8.39.
- Prova in una cartella di prova fuori dal repo: ERC-721 di OpenZeppelin, base Chainlink 2.5 e finto coordinatore 2.5 compilano insieme con 0.8.39 e pragma esatto.
- Le due librerie arrivano da: OpenZeppelin (`openzeppelin-contracts`) e Chainlink (`chainlink-brownie-contracts`, la copia pensata per Foundry).

## Rischi dichiarati e punti da verificare in implementazione
- **Conflitto di proprietario (aperto, da decidere):** la base Chainlink 2.5 porta con sé un proprio "proprietario" (con trasferimento in due passaggi). Ereditarla insieme a Ownable di OpenZeppelin non compila: due definizioni dello stesso controllo. Importare Ownable da solo funziona. Il contratto vero (task successive) dovrà usare un solo proprietario. Va deciso dall'utente, non in questa task.
- Le librerie vanno fissate a versioni precise (prova fatta con OpenZeppelin v5.7.0 e Chainlink 1.3.0).
- Il compilatore 0.9.0 esiste ma non viene usato: la scelta resta 0.8.39.

## Rimandati
→ Mint in due tempi: rifare sul contratto vero la parte di richiesta del test "richiesta e consegna", al posto del contratto di prova
→ Ricezione del numero casuale: rifare sul contratto vero i test "ID sconosciuto rifiutato", "chiamante non coordinatore rifiutato" e la parte di consegna del test "richiesta e consegna"
→ Costruttore e parametri fissi: importare ERC-721 e Ownable di OpenZeppelin, quando il contratto li usa
→ Costruttore e parametri fissi: decidere il proprietario unico (Ownable di OpenZeppelin o quello di Chainlink); completa la voce 2026-W51-01 del DevLog
→ Ricezione del numero casuale: fare in modo che la consegna non fallisca mai (vedi "Da valutare")
→ Ricezione del numero casuale: impedire che una seconda consegna per lo stesso ID sovrascriva il numero (vedi "Da valutare")
→ Mint in due tempi: impedire che chiunque possa far partire richieste a spese dell'abbonamento (vedi "Da valutare")

## Da valutare
Emerso dalla review del 2026-12-16. Sono idee abbozzate, non requisiti: da decidere nelle task di destinazione.

- **La consegna non deve fallire.** La documentazione di Chainlink (VRF 2.5, sicurezza) avverte che, se la consegna fallisce, il servizio non la ripete. Idea: davanti a un ID non valido la funzione esce senza modificare nulla, lasciando eventualmente un evento come traccia, invece di rifiutare. Il test "ID sconosciuto rifiutato" verificherebbe allora che non cambia niente.
- **Seconda consegna per lo stesso ID.** Idea: distinguere tre stati della richiesta (mai chiesta, in attesa, consegnata) e accettare il numero solo se è in attesa. La stessa verifica copre anche l'ID sconosciuto.
- **Richieste aperte a chiunque.** Idea: la richiesta non è una funzione libera, ma parte solo dall'interno del mint, dopo il controllo del permesso firmato con ID corsa monouso.

## Cosa è cambiato nel modello mentale
- **Prima:** l'oracolo "risponde con un payload", probabilmente JSON. Il test serviva a verificare che i dati fossero disponibili.
- **Dopo:** l'oracolo richiama una funzione del contratto con ID e numero. Il contratto deve controllare **chi** chiama e **per quale ID**. Il test verifica che un numero entri solo se richiesto.

## Task
- [x] Setup di Foundry, dipendenze e finto oracolo #moove

Passi interni (senza casella):

**Implementazione**
1. Verificare la versione di Foundry già installata (1.8.3) e inizializzare la configurazione del progetto.
2. Fissare il compilatore 0.8.39, coerente con il pragma.
3. Aggiungere solo le librerie necessarie (OpenZeppelin e Chainlink per VRF 2.5), con versioni fissate.
4. Preparare il finto oracolo 2.5 e il contratto di prova nella cartella dei test.

**Test (scritti prima dell'implementazione del contratto di prova)**
Ordine cambiato il 2026-12-13: si parte dal flusso, perché è la prima integrazione di VRF e Chainlink e così è più facile memorizzarla.
- Richiesta e consegna: dopo la richiesta e la consegna di un numero scelto dal test, il contratto lo associa all'ID giusto.
- ID sconosciuto: la consegna viene rifiutata.
- Chiamante diverso dal coordinatore: la consegna viene rifiutata.

**Finalizzazione**
- La compilazione e i tre test passano.
- Il compilatore e le librerie sono fissati nel repo e quindi riproducibili sul computer principale.
- Documentazione dell'ambiente: fatta fuori dal repo, nei file di studio (2026-12-16).
- Review del lavoro svolto.
- Commit.

Criteri di accettazione: compilazione senza errori; tre test verdi; nessuna dipendenza oltre a quelle necessarie.

Cambiato il 2026-12-16: l'import di ERC-721 e Ownable esce da questa task, perché nessun contratto li usa ancora.
