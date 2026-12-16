chiuso: cef8d55

# Checkpoint · 2026-12-15 13:30
`repo: Moove · branch: feat/setup-foundry · commit: aa90e3d · task: Setup di Foundry, dipendenze e finto oracolo #moove`

## Stato
- Implementazione 1-3 del piano fatta e committata: Foundry 1.8.3, compilatore 0.8.39 fissato, `forge-std` v1.18.0, OpenZeppelin v5.7.0 e Chainlink 1.3.0 come sottomoduli fissati a tag, `remappings.txt` con tre regole (`forge-std/`, `@openzeppelin/contracts/`, `@chainlink/contracts/`), `.vscode` ignorato. Compilazione di prova con quattro import riuscita; riproducibilità verificata in un clone (tre sottomoduli agli hash di `foundry.lock`). `foundry.lock` nel clone risulta modificato solo per le fine riga.
- Punto 4 (finto oracolo e contratto di prova) in corso, diviso in sei passi: (1) file di test e coordinatore istanziato: **fatto, un test verde** (costo base letto dal coordinatore); (2) abbonamento creato e finanziato; (3) contratto di prova e consumatore registrato; (4) test del flusso e richiesta; (5) consegna e controllo; (6) due test di rifiuto.
- Coordinatore creato in `setUp` con costo base 0,25 ETH, prezzo del gas 1 gwei, 4e15 wei per LINK (valori degli esempi pubblici di Chainlink, indicativi).
- Decisione di oggi: pagamento del coordinatore solo in valuta nativa (ETH). Riga già aggiunta al piano, non committata.
- Non committati: la modifica al piano e `test/TestVRF.t.sol` (impalcatura del passo 1, da cancellare quando arriva il test del flusso).
- Da provare ancora: che il finto coordinatore rifiuti da solo un ID sconosciuto; che il pagamento nativo vada dichiarato nella richiesta, altrimenti il mock addebita in LINK.

## Prossimo passo
1. Passo 2: nel test creare l'abbonamento (salvarne il numero in una variabile di stato), dare ETH al test con `vm.deal`, finanziare con la funzione nativa (non `fundSubscription`, che è per il LINK), con saldo molto alto (per esempio 100 ETH).
2. Verifica: leggere i dati dell'abbonamento e controllare che il saldo nativo sia uguale all'importo versato; `forge test` verde.
3. Poi passi 3-6 e finalizzazione: documentazione dell'ambiente, review, commit.

## File modificati non committati
- `docs/plan/2026-12-13-setup-foundry-finto-oracolo.md` (riga sulla decisione ETH)
- `test/` (nuovo: `TestVRF.t.sol`)

## Bozze devlog
#### 2026-12-13 · VRF 2.5 al posto della 2
`repo: Moove · branch: main · commit: 0cf9efd`
- **Problema:** serve scegliere la versione di VRF per sapere quale libreria e quale finto oracolo installare.
- **Tentativi:** valutate la 2 e la 2.5.
- **Scelta:** VRF 2.5 con Chainlink 1.3.0.
- **Perché:** la 2 dovrebbe essere deprecata.
- **Esito:** base di ricezione e finto coordinatore 2.5 compilano con 0.8.39; il coordinatore finto è ora istanziato in un test verde.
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

## Da chiedere
- Quale proprietario unico (OpenZeppelin o Chainlink) e perché: si chiede in "Costruttore e parametri fissi", non prima.
- Dove tenere la guida di setup standard di Foundry (cartella `docs/` del repo, o fuori dal repo perché serve a più progetti)?
