Specifica: `docs/SPEC.md`. Build: `forge build`. Test: `forge test`. Tag DevLog: `#moove`.

1. Perimetro: solo il contratto; server, ricompense ed eventi di Moove restano fuori.
2. Prezzo di mint fissato nel costruttore: nessuna funzione deve poterlo modificare.
3. Mint solo con permesso firmato (ID corsa, ricevente); ID corsa monouso.
4. Tratti (città, mezzo) derivati dal seme VRF, probabilità uguali, nessun tier.
5. L'admin può sospendere il mint, mai i trasferimenti.
6. TDD con forge e finto oracolo VRF.
