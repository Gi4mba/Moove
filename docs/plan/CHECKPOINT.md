chiuso: b695995
# Checkpoint · 2026-12-27 16:33
`repo: Moove · branch: feat/contract · commit: 43e59e1 · task: Permesso firmato e ID corsa monouso #moove`

## Stato
- Fatto: registro pubblico degli ID corsa usati e verifica interna del permesso (`_consumePermit`), che ricostruisce il messaggio da chiamante e ID corsa, controlla il firmatario e poi segna l'ID.
- Fatto: `test/PermitSigner.t.sol`, con contratto figlio che espone la verifica. Coperti permesso valido, firmatario diverso, ID corsa diverso, chiamante diverso.
- Test: 14 verdi su 14 (ultima esecuzione completa).
- Deciso: funzione dedicata, non modificatore; un solo errore `InvalidPermit` per i tre rifiuti; la corsa già usata avrà un errore suo.
- Resta: rifiuto della corsa già usata (anche con un permesso diverso), stesso utente con una seconda corsa, finalizzazione.
- Da valutare in chiusura: il caso "permesso mancante" del piano non ha un test dedicato.
- Modo di lavoro: il codice lo scrive l'utente, messaggi brevi e semplici, un passo alla volta.

## Prossimo passo
1. Scrivere il test della corsa già usata: prima chiamata valida, seconda rifiutata con un errore nuovo. Domanda aperta: quale permesso diverso può arrivare per la stessa corsa.
2. Verifica: il test deve fallire, perché il contratto oggi accetta di nuovo la stessa corsa.

## File modificati non committati
- `src/MooveContract.sol`
- `test/PermitSigner.t.sol` (nuovo)
- `docs/plan/CHECKPOINT.md`

## Da chiedere
- Niente.
