# Funzioni comuni. Eseguire gli script dalla cartella del progetto RStudio.
# Legge il documento iniziale e gli originali archiviati, senza accessi alla rete.

if (!file.exists("HousingModena.Rproj")) {
  stop("Apri HousingModena.Rproj e lavora dalla cartella principale del progetto.")
}

documento <- file.path("note", "Modena_dati_2015_2025.md")
argomenti <- c("residenti", "eta_media", "prezzi_vendita", "canoni_affitto",
               "studenti_unimore", "studenti_fuorisede", "redditi", "pil",
               "n_alloggiMO")

leggi_tabella <- function(sezione, n_colonne) {
  testo <- readLines(documento, encoding = "UTF-8", warn = FALSE)
  inizio <- which(startsWith(testo, sezione))
  if (length(inizio) != 1L) stop("Sezione non univoca: ", sezione)
  seguito <- seq.int(inizio + 1L, length(testo))
  intestazioni <- seguito[grepl("^#{1,3} ", testo[seguito])]
  fine <- if (length(intestazioni)) intestazioni[1] - 1L else length(testo)
  righe <- testo[seq.int(inizio + 1L, fine)]
  righe <- righe[startsWith(righe, "|")]
  if (length(righe) < 3L) stop("Tabella non trovata: ", sezione)
  celle <- lapply(righe, function(riga) {
    parti <- strsplit(riga, "|", fixed = TRUE)[[1]]
    trimws(parti[-1L])
  })
  if (any(lengths(celle) != n_colonne)) {
    stop("Numero di colonne inatteso nella sezione: ", sezione)
  }
  # La prima riga contiene i titoli; la seconda i separatori Markdown.
  dati <- as.data.frame(do.call(rbind, celle[-c(1L, 2L)]),
                        stringsAsFactors = FALSE)
  names(dati) <- paste0("V", seq_len(n_colonne))
  dati
}

numero_it <- function(x) {
  x <- trimws(x)
  assente <- is.na(x) | x == "n.d."
  pulito <- gsub("\\*|\u2020|\\(p\\)", "", x)
  pulito <- gsub(".", "", pulito, fixed = TRUE)
  pulito <- sub(",", ".", pulito, fixed = TRUE)
  pulito <- gsub("%", "", pulito, fixed = TRUE)
  pulito[assente] <- NA_character_
  numero <- suppressWarnings(as.numeric(trimws(pulito)))
  if (any(is.na(numero) & !assente)) stop("Valore numerico non riconosciuto.")
  numero
}

fonte_riga <- function(x) {
  ha_fonte <- grepl("\\]\\[[^]]+\\]", x)
  risultato <- rep("documento", length(x))
  risultato[ha_fonte] <- sub("^.*?\\]\\[([^]]+)\\].*$", "\\1",
                             x[ha_fonte], perl = TRUE)
  risultato
}

serie <- function(indicatore, anno, valore, unita, fonte_id,
                  territorio = "Comune di Modena",
                  livello = "comune", codice = "036023",
                  periodo = as.character(anno), tipo_periodo = "anno",
                  note = "", stato = NULL, file_origine = documento) {
  if (is.null(stato)) {
    stato <- ifelse(is.na(valore), "mancante", "riportato_nel_documento")
  }
  data.frame(
    indicatore = indicatore, anno = as.integer(anno), periodo = periodo,
    tipo_periodo = tipo_periodo, territorio = territorio,
    livello_territoriale = livello, codice_territorio = codice,
    unita = unita, valore = valore, fonte_id = fonte_id,
    stato_dato = stato, note = note, file_origine = file_origine,
    stringsAsFactors = FALSE
  )
}

leggi_csv <- function(file) {
  read.csv(file, colClasses = c(codice_territorio = "character"),
           na.strings = "NA", fileEncoding = "UTF-8",
           stringsAsFactors = FALSE, check.names = FALSE)
}

scrivi_csv <- function(dati, file) {
  dir.create(dirname(file), recursive = TRUE, showWarnings = FALSE)
  write.csv(dati, file, row.names = FALSE, na = "NA", fileEncoding = "UTF-8")
}

controlla <- function(dati) {
  chiave <- dati[c("indicatore", "periodo", "codice_territorio")]
  if (anyNA(chiave) || anyDuplicated(chiave)) stop("Chiavi mancanti o duplicate.")
  if (anyNA(dati$anno) || any(!dati$anno %in% 2015:2025)) {
    stop("Anno mancante o fuori dal periodo 2015-2025.")
  }
  if (any(!is.finite(dati$valore[!is.na(dati$valore)]))) stop("Valori non finiti.")
  if (any(is.na(dati$valore) != (dati$stato_dato == "mancante"))) {
    stop("Valori mancanti e stato del dato non coerenti.")
  }
  fonti <- read.csv("data/fonti.csv", fileEncoding = "UTF-8")
  if (any(!dati$fonte_id %in% fonti$fonte_id)) stop("Fonte assente dal registro.")
  gruppi <- split(dati, interaction(dati$indicatore, dati$codice_territorio,
                                    drop = TRUE))
  for (g in gruppi) {
    if (!setequal(g$anno, 2015:2025)) stop("Mancano righe per alcuni anni.")
    if (all(g$tipo_periodo == "mese")) {
      mesi <- format(seq(as.Date("2015-01-01"), as.Date("2025-12-01"),
                         by = "month"), "%Y-%m")
      if (!setequal(g$periodo, mesi)) stop("Sequenza mensile incompleta.")
    } else if (nrow(g) != 11L) {
      stop("Una serie annuale deve avere 11 righe, anche quando il valore e NA.")
    }
  }
  invisible(TRUE)
}

salva_argomento <- function(dati, argomento) {
  controlla(dati)
  scrivi_csv(dati, file.path("data", "processed", paste0(argomento, ".csv")))
  message(argomento, ": ", nrow(dati), " righe; ",
          sum(is.na(dati$valore)), " valori mancanti.")
}
