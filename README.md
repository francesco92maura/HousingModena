# Housing Modena

Analisi empirica della situazione abitativa del Comune di Modena,
nell'ambito del lavoro programmatico di ORA! Modena.
Periodo principale: 2015–2025.

Repository: https://github.com/francesco92maura/HousingModena

## Stato del progetto

Questa versione è eseguibile **senza collegamento a Internet** e importa
le tabelle del documento `note/Modena_dati_2015_2025.md`, datato 20 novembre 2026.
La revisione del 28 novembre 2026 aggiunge originali per famiglie, abitazioni
ed ERP, archiviati in `data/raw/`. Le altre serie mantengono i riferimenti
del documento iniziale, ancora da verificare direttamente.

Il documento fornito è conservato senza modifiche. La pipeline produce
dataset, tabelle, 14 grafici e un rapporto HTML con i limiti delle serie.
Il testo è organizzato in Demografia, Abitazioni, Economia e Demografia
e Housing; tutte le tabelle sono nell'appendice finale, con le fonti cliccabili.
Le nuove fonti e le discrepanze sono descritte in `note/fonti_abitative.md`.

## Requisiti

- R e RStudio.
- Quarto (incluso nelle versioni recenti di RStudio).
- Pacchetti R `knitr` e `rmarkdown` per il render, `xml2` per le pagine comunali
  archiviate e `readxl` per il file originale ISTAT; le elaborazioni usano R base.

Solo se i pacchetti mancano, nella console R:

```r
install.packages(c("knitr", "rmarkdown", "xml2", "readxl"))
```

La versione iniziale è stata controllata con R 4.6.1 e Quarto 1.10.19.
Le versioni R e dei pacchetti usati sono registrate in `output/sessionInfo.txt`
e nel rapporto. Le dipendenze non sono ancora bloccate con `renv`;
questa rimane una possibile aggiunta quando la prima pipeline sarà stabilizzata.

## Primo utilizzo in RStudio

1. Apri `HousingModena.Rproj`.
2. Nella **console R**, dalla cartella principale del progetto, esegui:

   ```r
   source("R/01_acquisisci.R", encoding = "UTF-8")
   ```

3. Apri `report.qmd` e premi **Render**.
4. Il rapporto viene scritto in `output/report.html`.

Il render esegue automaticamente `R/02_elabora.R` sui dataset tematici locali.
Non ripete l'acquisizione. Dopo un nuovo clone, eseguire sempre il punto 2:
i dataset elaborati sono esclusi da Git.

Per produrre solo dataset, tabelle e grafici, senza render:

```r
source("R/02_elabora.R", encoding = "UTF-8")
```

## Lavorare su un solo argomento

Per esempio, dopo avere modificato lo script dei redditi:

```r
source("R/acquisizione/redditi.R", encoding = "UTF-8")
```

Poi premi nuovamente **Render** sul rapporto. Lo script tematico aggiorna
soltanto `data/processed/redditi.csv`; le elaborazioni finali rileggono
anche gli altri dataset già disponibili.

Ogni script tematico funziona in una sessione R pulita, dalla radice del
progetto. Non cambiare la cartella di lavoro in `R/` o `R/acquisizione/`.
Le impostazioni RStudio disattivano il ripristino e il salvataggio automatico
del workspace, per evitare dipendenze da oggetti di sessioni precedenti.

Per famiglie e numerosità media si usa `R/acquisizione/residenti.R`.
Per abitazioni, ERP e disponibilità di informazioni sui vuoti si usa
`R/acquisizione/n_alloggiMO.R`. Anche questi script leggono file locali:
non ripetono i download a ogni esecuzione.

## Uso dal terminale

Se Rscript e Quarto sono disponibili nel percorso dei programmi:

```text
Rscript --vanilla R/01_acquisisci.R
quarto render
```

In RStudio è sufficiente il pulsante Render anche quando `quarto` non è
disponibile nel terminale di Windows.

## Organizzazione

```text
HousingModena.Rproj           Progetto RStudio
README.md                    Istruzioni operative
_quarto.yml                  Configurazione Quarto
report.qmd                   Rapporto con grafici; tabelle in appendice
note/
  Modena_dati_2015_2025.md    Documento fornito, conservato invariato
  metodologia.md             Definizioni, trasformazioni e limiti
  fonti_abitative.md          Nuove fonti, estrazioni e discrepanze
  estrazioni_alloggi.csv      Trascrizioni controllate dei PDF, con pagina
data/
  fonti.csv                  Registro dei riferimenti e delle acquisizioni
  raw/                       Originali acquisiti, conservati per data
  processed/                 Dataset generati: non modificare a mano
R/
  funzioni.R                 Lettura, formato comune e controlli
  01_acquisisci.R            Coordinatore dei nove argomenti
  acquisizione/              Uno script indipendente per argomento
  02_elabora.R               Indicatori, tabelle, grafici e controlli
output/                      Rapporto e risultati rigenerabili
```

I nomi dei percorsi sono relativi alla cartella di questo progetto.

## Come aggiungere una fonte originale

1. Conserva il file così come ricevuto/scaricato in
   `data/raw/ente/AAAA-MM-GG/`, senza sovrascrivere le versioni precedenti.
2. Aggiorna `data/fonti.csv` con URL, percorso locale, data effettiva di
   acquisizione e stato della verifica. Distinguere la pagina di origine
   dal download diretto; conservare l'impronta SHA-256 del file acquisito.
3. Modifica lo script dell'argomento affinché legga il nuovo originale e
   produca lo stesso schema di colonne.
4. Registra in `note/metodologia.md` filtri, definizioni, revisioni e differenze.
5. Esegui lo script, rigenera il rapporto e controlla i risultati.

I CSV finali riportano `fonte_id`, `file_origine`, `stato_dato` e `note`.
Il codice del Comune è una stringa, `036023`, per conservare lo zero iniziale.
`NA` indica un valore mancante; gli anni senza dati conservano comunque una riga.

## Git e GitHub: ciclo essenziale

Usa inizialmente il ramo `main`. Dopo una modifica coerente:

1. Controlla le differenze nel pannello **Git** di RStudio.
2. Seleziona solo i file relativi alla modifica.
3. Crea un **commit**, cioè un salvataggio nella storia locale, con un messaggio
   descrittivo: per esempio `Aggiunge la fonte comunale sui residenti`.
4. Usa **Push** per inviare i commit a GitHub.

Codice, documentazione e fonti redistribuibili vanno versionati.
`data/processed/`, `output/`, i file personali RStudio e le credenziali sono
esclusi tramite `.gitignore`. Le cartelle generate restano nel repository
grazie ai piccoli file `.gitkeep`.

Il file preesistente `test.R` è indipendente dalla pipeline.
Questa preparazione non crea commit e non pubblica modifiche su GitHub.
