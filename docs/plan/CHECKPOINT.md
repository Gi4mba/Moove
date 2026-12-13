# Checkpoint · 2026-12-13 13:23
`repo: Moove · branch: main · commit: 0cf9efd · task: Setup di Foundry, dipendenze e finto oracolo #moove`

## Stato
- Piano scritto e corretto in `docs/plan/2026-12-13-setup-foundry-finto-oracolo.md` (spostato da `docs/`; aggiunta la review alla finalizzazione; rischio su 0.8.39 e su Foundry già installato aggiornato; rimandati riallineati ai confini della SPEC).
- Task aperta. Nessun codice scritto nel repo: non c'è ancora configurazione di Foundry, né librerie, né test. Nessun test rosso o verde noto.
- Verificato in una cartella di prova fuori dal repo: compilatore 0.8.39 esiste; Foundry 1.8.3 già installato sul PC; ERC-721 di OpenZeppelin v5.7.0, base Chainlink 2.5 (v1.3.0) e finto coordinatore 2.5 compilano insieme con pragma esatto 0.8.39; una pausa riservata al proprietario con Pausable di OpenZeppelin compila insieme al proprietario di Chainlink.
- Decisioni dell'utente: VRF 2.5 (la 2 dovrebbe essere deprecata); compilatore 0.8.39 fissato; partire dal test del flusso positivo (richiesta e consegna), perché è la prima integrazione di VRF e Chainlink e così è più facile memorizzarla.
- Aperto, rimandato a "Costruttore e parametri fissi": quale proprietario unico usare (OpenZeppelin o Chainlink). Ereditare entrambi non compila. L'utente lo deciderà lì, perché i parametri del contratto vero si decidono dopo il setup dell'ambiente.
- L'utente ha chiarito (dopo la mia spiegazione) che la pausa del mint non dipende dal proprietario di Chainlink: nessuna divisione in più contratti.
- Letto nel codice del finto coordinatore, non ancora provato: rifiuta già per conto suo un ID sconosciuto e richieste senza abbonamento finanziato o da consumatore non registrato.

## Prossimo passo
1. Creare la configurazione di Foundry (compilatore 0.8.39, pragma uguale, indirizzi di importazione) e fissare OpenZeppelin v5.7.0 e Chainlink 1.3.0.
2. L'utente scrive il test del flusso: finto coordinatore, abbonamento finanziato con il contratto di prova come consumatore, richiesta, consegna di un numero scelto dal test, controllo che il numero sia associato all'ID giusto.
3. Lanciare `forge test`: il rosso atteso è un errore di compilazione perché il contratto di prova non esiste (un errore di importazione sarebbe un problema di ambiente).
4. Poi il contratto di prova (verde), poi i due test di rifiuto (ID sconosciuto: chiamare il contratto con l'indirizzo del coordinatore, non passare dal finto), poi finalizzazione: documentazione, review, commit.

## File modificati non committati
- Nessuno al momento del commit di questo file: piano e checkpoint sono sul branch `feat/setup-foundry`, dove prosegue la task.

## Bozze devlog
#### 2026-12-13 · VRF 2.5 al posto della 2
`repo: Moove · branch: main · commit: 0cf9efd`
- **Problema:** serve scegliere la versione di VRF per sapere quale libreria e quale finto oracolo installare.
- **Tentativi:** valutate la 2 e la 2.5.
- **Scelta:** VRF 2.5 con Chainlink 1.3.0.
- **Perché:** la 2 dovrebbe essere deprecata.
- **Esito:** base di ricezione e finto coordinatore 2.5 compilano con 0.8.39 in una cartella di prova; i test non sono ancora scritti.
- **Tag:** #moove #chainlink-vrf #foundry
- **Postabile:** no

#### 2026-12-13 · Due proprietari nello stesso contratto non compilano
`repo: Moove · branch: main · commit: 0cf9efd`
- **Problema:** ereditare insieme Ownable di OpenZeppelin e la base Chainlink 2.5, che ha già un proprio proprietario, dà errore del compilatore sul controllo riservato al proprietario.
- **Tentativi:** provato con entrambi (errore); provato con il solo proprietario di Chainlink più Pausable di OpenZeppelin (compila).
- **Scelta:** non ancora decisa; rimandata a "Costruttore e parametri fissi".
- **Esito:** la pausa del mint resta possibile con un solo proprietario; i test sul comportamento non sono ancora scritti. Resta aperta la scelta di quale proprietario usare.
- **Tag:** #moove #solidity #openzeppelin #chainlink-vrf
- **Postabile:** sì (sezione: conflitto di ereditarietà tra librerie)

#### 2026-12-13 · Il finto coordinatore rifiuta da solo gli ID sconosciuti
`repo: Moove · branch: main · commit: 0cf9efd`
- **Pattern:** il finto coordinatore 2.5 controlla l'ID della richiesta prima di chiamare il contratto, quindi un test "ID sconosciuto" passato dal finto non prova il controllo del contratto.
- **Implicazione:** per provare il controllo del contratto va chiamato direttamente con l'indirizzo del coordinatore.
- **Competenza:** progettare test che esercitano il codice proprio e non il doppione di prova.
- **Tag:** #moove #testing #foundry
- **Postabile:** no (da confermare dopo averlo provato; finora solo letto nel codice)

## Da chiedere
- Quale proprietario unico (OpenZeppelin o Chainlink) e perché: si chiede in "Costruttore e parametri fissi", non prima.
