# Fonti abitative aggiunte il 28 novembre 2026

Questa nota distingue gli originali dalle trascrizioni e rende esplicite
le scelte adottate. I collegamenti completi alle pagine e ai download,
la data di acquisizione, i percorsi locali e l'impronta SHA-256 sono in
`data/fonti.csv`. Gli originali sono conservati in `data/raw/`.

## Famiglie e componenti medi — Comune

Lo script `R/acquisizione/residenti.R` legge direttamente le tabelle HTML
archiviate dal portale comunale di rendicontazione:

- [Famiglie a Modena](https://modena.accountabilitypa.it/settori/indicatori-di-contesto/famiglie/famiglie-a-modena/):
  serie 2015–2025, da 84.034 a 85.361 famiglie.
- [Componenti a famiglia](https://modena.accountabilitypa.it/settori/indicatori-di-contesto/famiglie/componenti-a-famiglia/):
  2016–2025, con un decimale; 2015 non presente.

Le famiglie anagrafiche comprendono le persone sole e non coincidono con
i nuclei familiari statistici ISTAT. Si mantiene il perimetro comunale
anagrafico, coerente con la serie dei residenti già presente. Non si
concatenano conteggi anagrafici e censuari.

La [tavola A19d dell'Annuario 2025](https://www.comune.modena.it/argomenti/statistica/pubblicazioni/annuari/2021-2025/annuario-statistico-2025-1/demografia/dati-relativi-al-comune-di-modena-tav-a1-a33e/famiglie-residenti-per-numero-componenti-dal-1971-al-2025)
è conservata in CSV e PDF. La tabella per numero di componenti confronta
censimenti passati e 31/12/2025: non è una serie annuale 2015–2025.
Il totale 2025, 85.361, coincide con il portale; lo script verifica
automaticamente questa uguaglianza.

La [tavola A33d per tipologia](https://www.comune.modena.it/argomenti/statistica/pubblicazioni/annuari/2021-2025/annuario-statistico-2025-1/demografia/dati-relativi-al-comune-di-modena-tav-a1-a33e/famiglie-residenti-per-tipologia-dal-2000-al-2025-dati-assoluti),
anch'essa conservata in CSV e PDF, contiene totali differenti: 84.801
nel 2020, 84.785 nel 2024, 85.281 nel 2025; il portale riporta rispettivamente
85.718, 85.608 e 85.361. Il 2015 coincide a 84.034.
Si privilegia la serie completa del portale senza sostituire singoli anni.
La causa della divergenza non è documentata nelle fonti acquisite.

La media dei componenti è importata come pubblicata, senza aggiungere
decimali o derivarla dal rapporto residenti totali/famiglie, che includerebbe
anche i residenti nelle convivenze anagrafiche. La precisione limitata e
le divergenze tra tavole richiedono cautela nelle analisi di variazione.

## Abitazioni — CRESME e ISTAT

Il [PDF CRESME pubblicato da ANCE](https://www.anceemilia.it/download-attachment/124395)
è archiviato senza modifiche. A pagina PDF 35, riga Modena, riporta:

| Anno | Occupate da residenti | Non occupate da residenti | Totale |
|---|---:|---:|---:|
| 2019 | 82.712 | 13.003 | 95.715 |
| 2021 | 83.472 | 12.330 | 95.802 |

È una fonte secondaria dichiarata: «elaborazioni CRESME su dati ISTAT».
Le sei celle sono trascritte in `note/estrazioni_alloggi.csv` e verificate
visivamente sulla pagina originale. Il file di estrazione è una derivazione,
non viene presentato come un originale dell'ente.

Per il 2023 si usa la [diffusione ISTAT per sezioni di censimento](https://www.istat.it/notizia/dati-per-sezioni-di-censimento/).
Dallo ZIP `Dati_regionali_2023.zip` sono stati estratti senza modifiche
`R08_Emilia-Romagna_2023_sezioni.xlsx` e `TRACCIATO FILE REGIONALI.xlsx`.
Si conservano questi membri originali, non l'intero archivio nazionale
da circa 261 MB. Pagina di origine e URL dello ZIP restano registrati.

Lo script `R/acquisizione/n_alloggiMO.R`:

1. legge il foglio regionale con `readxl`;
2. seleziona `PROCOM == "036023"`, mantenendo il codice come testo;
3. controlla che le 2.186 sezioni selezionate non siano duplicate,
   che i valori siano interi non negativi, non mancanti e non oscurati;
4. somma `A8` (totale), `A2` (occupate da almeno un residente) e `A3`
   (vuote oppure occupate solo da non residenti), senza escludere sezioni
   fittizie o aggiungere totali comunali;
5. verifica `A8 = A2 + A3` per ogni sezione e per il totale.

Risultato 2023: **96.572 abitazioni**, di cui **83.842 occupate da residenti**
e **12.730 vuote oppure occupate soltanto da non residenti**.
`A5` riguarda altri tipi di alloggio e non entra nel totale delle abitazioni.

La nota metodologica ISTAT, pagine 2–3, segnala il riallineamento degli
archivi catastali e affinamenti del collegamento famiglie–abitazioni.
Per il 2021 erano usati archivi catastali del 2020; per il 2023, del 2023.
Le variazioni non dipendono quindi soltanto da nuova edificazione.
Si mostrano punti, senza interpolazione, indici temporali o tassi di crescita
dello stock ottenuti collegando fonti e lavorazioni diverse.

## ERP — Comune e gestione provinciale

La [rilevazione regionale sulle domande e assegnazioni ERP 2024](https://territorio.regione.emilia-romagna.it/osservatorio-delle-politiche-abitative/studi-e-ricerche/misure-di-sostegno-alle-famiglie/domanda-di-erp-e-di-fondo-sociale/analisi-delle-domande-e-delle-assegnazioni-erp-2024-in-emilia-romagna.pdf),
pagina PDF 37 (numero stampato 36), riga Modena, indica **2.668 alloggi ERP
al 31/12/2024**. Il totale provinciale della stessa tabella è 6.196:
non va attribuito al Comune.

Il [resoconto consiliare del 28 febbraio 2025](https://atti-ricerca.comune.modena.it/AttiVisualizzatore/stampaVerbale/26680902?fId=29249726&sbustato=true&stampa=29249712),
pagina 34, riporta nell'intervento di Alberto Bignardi **216 alloggi ERP
sfitti**, di cui **63 in condizioni critiche**, per i quali cita lavori
superiori a 25.000 euro. Il dataset usa lo stato `dichiarato_in_seduta`
e la data `2025-02-28`. Sono dati citati in una seduta pubblica,
non una certificazione tecnica di inagibilità o un inventario al 31 dicembre.
I 63 sono un sottoinsieme dei 216, non una quantità da aggiungere.

La [relazione sulla gestione ACER al 31/12/2024](https://www.aziendacasamo.it/data/files/AcerMO_Consuntivo%2031-12-2024_e_Relazioni_638859259474231813.pdf),
pagina 18, contiene dati 2022–2024 sugli ERP vuoti **nel perimetro
gestito dall'azienda in ambito provinciale**, non solo nel Comune.
Sono trascritte tre categorie:

| Categoria ACER | 2022 | 2023 | 2024 |
|---|---:|---:|---:|
| Manutenzione in corso | 165 | 169 | 151 |
| Sospeso per inagibilità | 18 | 21 | 21 |
| Sospeso per programma di ristrutturazione | 26 | 40 | 48 |

Queste categorie non esauriscono l'indisponibilità. La tavola contiene
anche disponibilità per assegnazione, piani di investimento, vendita,
demolizione e altre cause. **Il totale 2024 stampato è 732, mentre la
somma delle righe numeriche è 832.** L'incongruenza è stata verificata
sulla pagina originale: il totale non viene importato, né corretto
implicitamente. La tabella successiva sugli immobili propri ACER riguarda
gli ERS e non viene mescolata agli ERP.

## Vuoti, non occupati e non agibili

Secondo la [definizione ISTAT](https://www.istat.it/comunicato-stampa/abitazioni-occupate/),
«non occupate» comprende le abitazioni vuote **e** quelle occupate soltanto
da non residenti. Non permette di isolare i vuoti effettivi, gli sfitti,
le abitazioni agibili o quelle disponibili sul mercato.

La ricerca non ha individuato, nelle fonti acquisite, una serie comunale
2015–2025 distinta dei vuoti effettivi. Il relativo indicatore conserva
11 valori `NA`. Ciò documenta un limite della raccolta, non prova
l'inesistenza di dati presso gli enti.

Il confronto tra famiglie e abitazioni usa conteggi comunali e un unico
asse, ma non trasforma la loro differenza in offerta libera o fabbisogno.
Non si calcola una quota di sfitti ERP usando date o perimetri diversi.

## Aggiornare il lavoro

Per aggiornare famiglie e componenti modificare soltanto
`R/acquisizione/residenti.R`; per abitazioni ed ERP usare
`R/acquisizione/n_alloggiMO.R`. Conservare ogni nuovo originale in una
nuova cartella datata, aggiornare il registro delle fonti e documentare
eventuali revisioni. I PDF richiedono una trascrizione controllata quando
non è disponibile una tabella strutturata; dal file di estrazione in poi
dataset, tabelle e grafici sono rigenerati da R.
