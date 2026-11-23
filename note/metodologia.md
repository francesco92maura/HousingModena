# Metodo e trasformazioni

## Provenienza e stato

La base iniziale è il documento `Modena_dati_2015_2025.md`, datato
20 novembre 2026 e copiato nel progetto il 23 novembre 2026 senza modifiche.
Il codice legge le tabelle Markdown e ne verifica la struttura.
Non sono stati scaricati né verificati nuovamente gli originali degli enti.
Le formule sono riproducibili; la verifica primaria delle osservazioni resta
un'attività distinta. Gli URL citati sono elencati in `data/fonti.csv`.

La data di acquisizione degli originali rimane vuota fino al loro recupero.
Per una nuova versione, conservare il precedente originale e documentare
ogni revisione. Non modificare il documento di partenza per correggere dati:
registrare la correzione, la fonte e la trasformazione nello script tematico.

## Schema delle osservazioni

| Colonna | Significato |
|---|---|
| indicatore | Misura identificata senza ambiguità |
| anno | Anno solare, d'imposta o anno finale accademico |
| periodo | Anno, mese AAAA-MM o anno accademico AAAA/AA |
| tipo_periodo | anno, mese, anno_imposta, anno_accademico |
| territorio / livello_territoriale | Comune, Provincia o Italia |
| codice_territorio | Stringa: 036023, ITH54 o IT |
| unita | Unità di misura esplicita |
| valore | Numero; NA se mancante |
| fonte_id | Riferimento al registro delle fonti |
| stato_dato | Disponibile nel documento, mancante, inferito, discrepanza, provvisorio o stima |
| note | Definizioni e motivi di esclusione o mancata disponibilità |
| file_origine | File locale effettivamente letto |

`serie_annuali.csv` aggiunge il numero di mesi disponibili, il valore di
dicembre, la variazione annuale percentuale e l'indice 2015 = 100.
Queste colonne rimangono NA quando non pertinenti o non calcolabili.
Le unità sono euro correnti, salvo gli indicatori del PIL totale in volume.

## Registro delle trasformazioni iniziali

| Passaggio | Input | Operazione | Output |
|---|---|---|---|
| Importazione tematica | Tabelle del documento | Selezione della tabella; conversione di separatori italiani, marcatori e n.d.; aggiunta di territorio, periodo, fonte, stato e note | Otto CSV tematici |
| Annualizzazione immobiliare | 132 mesi per ciascuna misura | Media aritmetica dei 12 mesi; dicembre separato; con un mese NA la media resta NA | Serie annuali di prezzi/canoni richiesti |
| Reddito medio | Ammontare e frequenza del reddito complessivo | Ammontare / frequenza, prima dell'arrotondamento | Reddito medio per soggetto |
| Variazione annuale | Livelli di anni consecutivi | 100 × (valore / valore anno precedente − 1) | Variazioni per le serie considerate confrontabili |
| Indice temporale | Livello e base 2015 della medesima serie | 100 × valore / valore 2015 | Indice 2015 = 100 |
| Confronto PIL | PIL pro capite nominale provinciale e nazionale | Abbinamento sullo stesso anno; 100 × Modena / Italia | Tabella di confronto |
| Copertura | Serie annuali | Conteggio separato di valori presenti, mancanti, inferiti e stime | Tabella di copertura e dettaglio dei mancanti |

I calcoli non arrotondano i valori intermedi. Il rapporto arrotonda soltanto
la visualizzazione. Gli indicatori immobiliari originari sono già arrotondati
dalla fonte; i decimali delle medie non implicano maggiore precisione.

Le variazioni sono calcolate per residenti, prezzi, canoni, reddito medio e
PIL pro capite nominale. Per il 2015 la variazione annuale resta NA:
questa versione importa i livelli dal 2015 e non il dato ausiliario 2014.
Gli indicatori già espressi come variazione del PIL reale sono importati
come tali e non vengono differenziati ulteriormente.

## Scelte per argomento

- **Residenti:** anagrafe comunale al 31 dicembre; conservata la revisione 2024
  a 184140 riportata nel documento. Non concatenare la serie statistica ISTAT.
- **Età media:** scelte tra DUP e portale conservate; nessuna spiegazione
  inventata per le discrepanze. La precisione numerica non è uniformata
  artificialmente nella fase di importazione.
- **Vendite e affitti:** indicatori richiesti per case e appartamenti nel Comune.
  La media temporale non è una media ponderata delle transazioni.
  Nessuna equivalenza con prezzi di rogito, contratti esistenti o stanze.
  Lo storico consultato nel novembre 2026 include revisioni retroattive.
- **Studenti:** usare sede didattica e anno accademico, non sede amministrativa
  o intero ateneo. Nel 2016/17 si conserva il totale 14676 con nota sulla
  somma delle componenti 14658. Il 2018/19 è inferito territorialmente.
  Nessun tasso di crescita, né linea che suggerisca una serie armonizzata.
  Post-laurea comunale e totale richiesto rimangono NA.
- **Fuorisede:** il sostituto disponibile è la residenza fuori provincia,
  che può includere pendolari. Non usare borsisti, rispondenti a sondaggi
  o provincia del diploma come se fossero la medesima popolazione.
- **Redditi:** anno d'imposta; ammontare e frequenza del reddito complessivo,
  inclusi i redditi negativi ed esclusi quelli zero. Non usare come
  denominatore contribuenti totali o popolazione residente.
  La media non misura reddito netto, familiare o potere d'acquisto.
- **PIL:** provincia ITH54 e Italia; stessa misura nominale, revisioni
  Eurostat non sincronizzate (10/02/2026 e 07/10/2026).
  Il 2025 nazionale è provvisorio. Non sostituire PIL con valore aggiunto.
  La stima comunale SVIMEZ 2022 e la stima provinciale Prometeia 2025
  restano indicatori separati; non colmano lacune.

## Controlli automatici e limiti

Gli script controllano chiavi duplicate, anni fuori intervallo, riferimenti
assenti dal registro, valori non finiti, coerenza tra NA e stato, presenza
delle righe per gli 11 anni e sequenza dei 132 mesi per l'immobiliare.
Il denominatore del reddito deve essere positivo quando disponibile.
Un controllo fallito interrompe l'esecuzione con un messaggio.

Questi controlli verificano la coerenza tecnica, non certificano la fonte.
Il parser iniziale dipende dalla struttura delle tabelle del documento:
per nuove fonti, sostituire la lettura nel solo script interessato.
La tabella di copertura conta anche osservazioni inferite e stime,
mostrandole separatamente.

I grafici mantengono le lacune e non presentano i dati universitari
eterogenei come una linea continua. Gli importi non vengono deflazionati.
Non si traggono conclusioni causali o stime di domanda abitativa dai soli
andamenti descrittivi.
