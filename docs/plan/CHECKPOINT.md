# Checkpoint · 2026-12-26 18:50
`repo: Moove · branch: feat/contract · commit: b1ebd4d · task: Permesso firmato e ID corsa monouso #moove`

## Stato
- Piano scritto: `docs/plan/2026-12-26-permesso-firmato-id-corsa-monouso.md`. Riga in settimana 2026-W52.
- Nessun codice e nessun test ancora scritto.
- Deciso: messaggio firmato da `permitSigner` con wallet ricevente e ID corsa; il contratto verifica firma e chiamante; registro degli usati per solo ID corsa.
- Ordine dei test: permesso valido, rifiuto per firma, rifiuto per chiamante, poi ID corsa.
- Primo test: la verifica si chiama dal contratto figlio di test; è accettata se l'ID corsa passa da `false` a `true` nel mapping.
- Aperto: funzione dedicata o modificatore per la verifica.
- Chiarito: l'hash è l'impronta del messaggio e non usa chiavi; la firma si ottiene firmando l'hash con la chiave privata.

## Prossimo passo
1. Scrivere il test del permesso valido. La chiave di prova e la firma si fanno con i cheatcode di Forge.
2. Verifica: il test deve fallire perché la verifica non esiste ancora.

## File modificati non committati
- Nessuno: piano e checkpoint sono committati insieme.

## Da chiedere
- Niente.
