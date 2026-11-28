# Abitazioni nel Comune; ERP comunale e contesto ACER provinciale separato.
# Nessuna interpolazione. Le trascrizioni dei PDF sono in note/estrazioni_alloggi.csv.
local({
  source("R/funzioni.R", local = TRUE, encoding = "UTF-8")
  if (!requireNamespace("readxl", quietly = TRUE)) {
    stop('Installa il pacchetto readxl: install.packages("readxl").')
  }
  registro <- read.csv("data/fonti.csv", stringsAsFactors = FALSE,
                       fileEncoding = "UTF-8")
  estrazioni <- "note/estrazioni_alloggi.csv"
  estratti <- leggi_csv(estrazioni)
  serie_pdf <- split(estratti, interaction(estratti$indicatore,
                                          estratti$codice_territorio, drop = TRUE))
  dati <- do.call(rbind, lapply(serie_pdf, function(g) {
    anni <- 2015:2025
    i <- match(anni, g$anno)
    valori <- g$valore[i]
    periodo <- ifelse(is.na(i), as.character(anni), g$periodo[i])
    tipo <- ifelse(is.na(i), "anno", g$tipo_periodo[i])
    fonte <- g$fonte_id[1]
    pdf <- registro$file_originale[match(fonte, registro$fonte_id)]
    if (is.na(pdf) || !file.exists(pdf)) stop("Originale PDF assente: ", fonte)
    note <- ifelse(is.na(i), "Anno non disponibile nelle fonti acquisite.",
      paste(g$note[i], "Trascrizione controllata del PDF, pagina", g$pagina_pdf[i],
            "; file di estrazione:", estrazioni))
    serie(g$indicatore[1], anni, valori, "alloggi", fonte,
          territorio = g$territorio[1], livello = g$livello_territoriale[1],
          codice = g$codice_territorio[1], periodo = periodo, tipo_periodo = tipo,
          stato = ifelse(is.na(valori), "mancante",
            if (fonte == "erp_consiglio_2025") "dichiarato_in_seduta" else "trascritto_da_fonte"),
          note = note, file_origine = estrazioni)
  }))

  # ISTAT 2023: un originale regionale, estratto senza modifiche dallo ZIP.
  file_istat <- "data/raw/istat/2026-11-28/R08_Emilia-Romagna_2023_sezioni.xlsx"
  colonne <- names(readxl::read_excel(file_istat, n_max = 0))
  richieste <- c("PROCOM", "COMUNE", "SEZ21_ID", "A2", "A3", "A8")
  if (!all(richieste %in% colonne)) stop("Tracciato ISTAT inatteso.")
  d <- readxl::read_excel(file_istat,
    col_types = ifelse(colonne %in% richieste, "text", "skip"))
  d <- as.data.frame(d[d$PROCOM == "036023", ])
  if (nrow(d) == 0L || anyNA(d) || anyDuplicated(d$SEZ21_ID) ||
      any(d$COMUNE != "Modena")) stop("Sezioni di Modena mancanti o duplicate.")
  # Inclusa ogni sezione del Comune, anche le sezioni fittizie; nessun totale aggiunto.
  for (campo in c("A2", "A3", "A8")) {
    x <- suppressWarnings(as.numeric(d[[campo]]))
    if (anyNA(x) || any(!is.finite(x)) || any(x < 0) || any(x != floor(x))) {
      stop("Valori mancanti, oscurati o non validi in ISTAT: ", campo)
    }
    d[[campo]] <- x
  }
  if (any(d$A2 + d$A3 != d$A8)) stop("A2 + A3 diverso da A8 in ISTAT.")
  mappa <- c(abitazioni_totali = "A8", abitazioni_occupate_residenti = "A2",
              abitazioni_non_occupate_residenti = "A3")
  for (indicatore in names(mappa)) {
    i <- which(dati$indicatore == indicatore & dati$anno == 2023)
    if (length(i) != 1L) stop("Riga annuale 2023 non univoca.")
    dati$valore[i] <- sum(d[[mappa[[indicatore]]]])
    dati$fonte_id[i] <- "alloggi_istat_2023"
    dati$stato_dato[i] <- "calcolato_da_fonte"
    dati$file_origine[i] <- file_istat
    dati$note[i] <- paste("Somma", mappa[[indicatore]], "delle", nrow(d),
      "sezioni con PROCOM=036023. A8=A2+A3; esclusi altri tipi di alloggio A5.",
      "Revisione degli archivi e del collegamento famiglie-abitazioni nel 2023:",
      "variazioni rispetto al 2021 non interpretabili come sole nuove costruzioni.",
      "A3 include abitazioni vuote e occupate soltanto da non residenti.")
  }
  # Il dato sugli sfitti/vuoti effettivi non si ricava da A3.
  dati <- rbind(dati, serie("abitazioni_vuote", 2015:2025, NA_real_, "abitazioni",
    "istat_abitazioni_definizione",
    note = paste("Serie comunale separata dei vuoti effettivi non reperita.",
                 "A3 include anche occupazione da non residenti.",
                 "Non identifica agibilita o disponibilita sul mercato."),
    file_origine = "data/raw/istat/2026-11-28/abitazioni-definizioni.html"))
  dati <- dati[order(dati$indicatore, dati$anno), ]
  # Verifica anche i totali trascritti dal PDF CRESME.
  tot <- dati[dati$indicatore == "abitazioni_totali", ]
  occ <- dati[dati$indicatore == "abitazioni_occupate_residenti", ]
  non <- dati[dati$indicatore == "abitazioni_non_occupate_residenti", ]
  if (any(tot$valore != occ$valore + non$valore, na.rm = TRUE)) {
    stop("Stock abitativo diverso da occupate + non occupate.")
  }
  salva_argomento(dati, "n_alloggiMO")
})
