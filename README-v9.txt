TUMBLE LAUNCHER v9 — UPLOAD ONLINE

COSA CAMBIA
- Il publisher può pubblicare un gioco tramite link come prima.
- In alternativa può caricare un singolo file .html/.htm dal PC.
- Il file viene caricato nello spazio online Supabase Storage (bucket pubblico "tumble-games").
- Il launcher salva il link pubblico nel catalogo giochi, così gli altri utenti possono avviarlo.

ATTIVAZIONE SPAZIO ONLINE
1. Apri il progetto Supabase già configurato nel launcher.
2. Vai su SQL Editor > New query.
3. Apri storage-setup.sql, copia tutto il contenuto e premi Run.
4. Sostituisci i file del sito con quelli di questa cartella e pubblica il nuovo index.html.
5. Accedi al launcher con un account che abbia ruolo publisher o admin e prova a pubblicare un file HTML.

LIMITI IMPORTANTI
- Upload singolo file HTML fino a 50 MB.
- Questa prima versione non carica cartelle di asset (CSS, immagini, audio, modelli) né ZIP. I giochi HTML che dipendono da file separati devono prima essere resi autosufficienti in un solo HTML o ospitati altrove e aggiunti con link.
- I file caricati nel bucket sono pubblici: chiunque abbia il link può scaricarli/aprirli. Non caricare dati privati.
- Non mettere mai nel sito la chiave service_role/secret. Il launcher usa la chiave publishable già presente.
- Lo spazio e i limiti effettivi dipendono dal piano e dalle quote del progetto Supabase.

DATABASE
Il database.sql originale resta invariato. Esegui storage-setup.sql in aggiunta al database già configurato; non serve ricreare tabelle o account.
