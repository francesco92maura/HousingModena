# Residenti, famiglie anagrafiche e componenti medi per famiglia nel Comune.
# Le famiglie anagrafiche non coincidono con i "nuclei familiari" ISTAT.
local({
  source("R/funzioni.R", local = TRUE, encoding = "UTF-8")
  d <- leggi_tabella("## 1. Numero", 3)
  dati <- serie("residenti", d$V1, numero_it(d$V2), "persone",
                fonte_riga(d$V3), note = "Anagrafe comunale al 31 dicembre.")
  dati$note[dati$anno == 2024] <- paste(
    "184140: revisione riportata nella monografia 2025;",
    "il precedente annuario riportava 184100.")
  if (!requireNamespace("xml2", quietly = TRUE)) {
    stop('Installa il pacchetto xml2: install.packages("xml2").')
  }
  cartella <- "data/raw/comune/2026-11-28"
  leggi_indicatore_comunale <- function(nome, anni_attesi) {
    pagina <- xml2::read_html(file.path(cartella, nome))
    tabelle <- xml2::xml_find_all(pagina, "//table")
    if (length(tabelle) != 1L) stop("Tabella comunale non univoca: ", nome)
    righe <- xml2::xml_find_all(tabelle, ".//tr")
    celle <- lapply(righe, function(r) {
      trimws(xml2::xml_text(xml2::xml_find_all(r, "./td")))
    })
    if (any(lengths(celle) != 3L) ||
        !identical(celle[[1]][1:2], c("Anno", "Valore"))) {
      stop("Struttura della tabella comunale cambiata: ", nome)
    }
    d <- as.data.frame(do.call(rbind, celle[-1]), stringsAsFactors = FALSE)
    risultato <- data.frame(anno = as.integer(d[[1]]), valore = numero_it(d[[2]]))
    if (anyNA(risultato) || anyDuplicated(risultato$anno) ||
        !setequal(risultato$anno, anni_attesi)) {
      stop("Anni o valori inattesi: ", nome)
    }
    risultato
  }
  famiglie <- leggi_indicatore_comunale("famiglie.html", 2015:2025)
  componenti <- leggi_indicatore_comunale("componenti.html", 2016:2025)
  # Controllo incrociato del 2025 con la tavola A19d dell'Annuario.
  a19 <- read.csv(file.path(cartella, "a19d_25.csv"), sep = ";",
                  header = FALSE, colClasses = "character", fileEncoding = "UTF-8")
  totale_2025 <- numero_it(a19[which(trimws(a19[[1]]) == "TOTALE")[1], 7])
  if (totale_2025 != famiglie$valore[famiglie$anno == 2025]) {
    stop("Il totale famiglie 2025 non coincide con la tavola A19d.")
  }
  anni <- 2015:2025
  media <- componenti$valore[match(anni, componenti$anno)]
  dati <- rbind(dati,
    serie("famiglie", anni, famiglie$valore[match(anni, famiglie$anno)],
          "famiglie anagrafiche", "famiglie_comune",
          stato = "acquisito_da_fonte",
          file_origine = file.path(cartella, "famiglie.html"),
          note = paste("Serie comunale di rendicontazione, copia del 28/11/2026.",
            "Il totale 2025 coincide con A19d; A33d ha totali differenti per alcuni anni.",
            "Definizione anagrafica, non nuclei familiari ISTAT.")),
    serie("componenti_medi_famiglia", anni, media, "persone per famiglia",
          "componenti_comune",
          stato = ifelse(is.na(media), "mancante", "acquisito_da_fonte"),
          file_origine = file.path(cartella, "componenti.html"),
          note = ifelse(is.na(media),
            "2015 non pubblicato nella pagina acquisita; nessuna ricostruzione.",
            paste("Valore pubblicato dal portale comunale con un decimale.",
                  "Non ricalcolato da residenti totali/famiglie:",
                  "i residenti totali includono anche le convivenze."))))
  salva_argomento(dati, "residenti")
})
