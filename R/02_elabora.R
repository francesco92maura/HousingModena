# Legge i nove dataset tematici locali.
# Ricalcola indicatori, tabelle e grafici; non scarica dati dalla rete.
local({
  source("R/funzioni.R", local = TRUE, encoding = "UTF-8")
  file <- file.path("data", "processed", paste0(argomenti, ".csv"))
  if (any(!file.exists(file))) {
    stop('Mancano dataset tematici. Esegui source("R/01_acquisisci.R", encoding = "UTF-8").')
  }
  dati <- do.call(rbind, lapply(file, leggi_csv))
  controlla(dati)

  annuali <- dati[dati$tipo_periodo != "mese", ]
  annuali$n_mesi <- NA_integer_
  annuali$valore_dicembre <- NA_real_
  mensili <- dati[dati$tipo_periodo == "mese", ]
  gruppi_mese <- split(mensili, interaction(mensili$indicatore, mensili$anno,
                                           mensili$codice_territorio, drop = TRUE))
  for (g in gruppi_mese) {
    riga <- g[1, ]
    riga$periodo <- as.character(riga$anno)
    riga$tipo_periodo <- "anno"
    riga$n_mesi <- sum(!is.na(g$valore))
    # Non usare na.rm = TRUE: una media parziale non e una media dei 12 mesi.
    riga$valore <- if (riga$n_mesi == 12L) mean(g$valore) else NA_real_
    riga$valore_dicembre <- g$valore[substr(g$periodo, 6, 7) == "12"]
    riga$stato_dato <- if (is.na(riga$valore)) "mancante" else "calcolato_da_documento"
    riga$note <- paste(riga$note, "Media aritmetica dei 12 indicatori mensili.",
                       if (riga$n_mesi < 12L) "Media non calcolata: mesi mancanti." else "")
    annuali <- rbind(annuali, riga)
  }

  # Calcolo del reddito medio sui numeratori e denominatori del documento.
  idx <- which(annuali$indicatore == "reddito_medio")
  ammontare <- annuali[annuali$indicatore == "reddito_complessivo", ]
  frequenza <- annuali[annuali$indicatore == "soggetti_reddito_complessivo", ]
  num <- ammontare$valore[match(annuali$anno[idx], ammontare$anno)]
  den <- frequenza$valore[match(annuali$anno[idx], frequenza$anno)]
  if (any(den <= 0, na.rm = TRUE)) stop("Denominatore del reddito non positivo.")
  annuali$valore[idx] <- num / den
  annuali$stato_dato[idx] <- ifelse(is.na(num / den), "mancante", "calcolato_da_documento")
  annuali$note[idx] <- paste(annuali$note[idx], "Media ricalcolata: ammontare / frequenza.")
  annuali <- annuali[order(annuali$indicatore, annuali$codice_territorio, annuali$anno), ]
  rownames(annuali) <- NULL
  controlla(annuali)

  annuali$variazione_annua_pct <- NA_real_
  annuali$indice_2015_100 <- NA_real_
  confrontabili <- c("residenti", "prezzo_vendita_richiesto",
                     "canone_affitto_richiesto", "reddito_medio", "pil_pro_capite")
  gruppi <- split(seq_len(nrow(annuali)),
                   interaction(annuali$indicatore, annuali$codice_territorio, drop = TRUE))
  for (indici in gruppi) {
    g <- annuali[indici, ]
    if (!g$indicatore[1] %in% confrontabili) next
    precedente <- g$valore[match(g$anno - 1L, g$anno)]
    variazione <- 100 * (g$valore / precedente - 1)
    variazione[is.na(precedente) | precedente == 0] <- NA_real_
    annuali$variazione_annua_pct[indici] <- variazione
    base <- g$valore[g$anno == 2015]
    if (length(base) == 1L && !is.na(base) && base != 0) {
      annuali$indice_2015_100[indici] <- 100 * g$valore / base
    }
  }
  scrivi_csv(annuali, "data/processed/serie_annuali.csv")

  fonti <- read.csv("data/fonti.csv", stringsAsFactors = FALSE, fileEncoding = "UTF-8")
  copertura <- do.call(rbind, lapply(gruppi, function(i) {
    g <- annuali[i, ]
    riferimenti <- unique(g$fonte_id)
    if (g$indicatore[1] == "famiglie") {
      riferimenti <- unique(c(riferimenti, "famiglie_a19d", "famiglie_a33d"))
    }
    if ("alloggi_istat_2023" %in% riferimenti) {
      riferimenti <- unique(c(riferimenti, "istat_tracciato_2023", "istat_metodo_2023"))
    }
    f <- fonti[match(riferimenti, fonti$fonte_id), ]
    data.frame(indicatore = g$indicatore[1], territorio = g$territorio[1],
               anni_con_valore = sum(!is.na(g$valore)),
               anni_mancanti = sum(is.na(g$valore)),
               attribuzioni_inferite = sum(g$stato_dato == "attribuzione_inferita"),
               stime = sum(g$stato_dato == "stima"),
               dichiarazioni = sum(g$stato_dato == "dichiarato_in_seduta"),
               fonte_id = paste(riferimenti, collapse = ";"),
               url_fonti = paste(unique(f$url[nzchar(f$url)]), collapse = ";"),
               url_download = paste(unique(f$url_download[nzchar(f$url_download)]),
                                     collapse = ";"))
  }))
  scrivi_csv(copertura, "output/tabelle/copertura.csv")
  scrivi_csv(annuali, "output/tabelle/serie_annuali.csv")
  scrivi_csv(annuali[is.na(annuali$valore), ], "output/tabelle/dati_mancanti.csv")

  mo <- annuali[annuali$indicatore == "pil_pro_capite" &
                  annuali$codice_territorio == "ITH54", ]
  it <- annuali[annuali$indicatore == "pil_pro_capite" &
                  annuali$codice_territorio == "IT", ]
  confronto <- data.frame(
    anno = mo$anno, modena_eur_abitante = mo$valore,
    italia_eur_abitante = it$valore[match(mo$anno, it$anno)]
  )
  confronto$modena_su_italia_100 <- 100 * confronto$modena_eur_abitante /
    confronto$italia_eur_abitante
  scrivi_csv(confronto, "output/tabelle/confronto_pil.csv")

  # Confronto di consistenze; non misura abitazioni disponibili o fabbisogno.
  fam <- annuali[annuali$indicatore == "famiglie", ]
  stock <- annuali[annuali$indicatore == "abitazioni_totali", ]
  confronto_casa <- data.frame(
    anno = fam$anno, famiglie = fam$valore,
    abitazioni = stock$valore[match(fam$anno, stock$anno)],
    fonte_famiglie = fam$fonte_id,
    fonte_abitazioni = stock$fonte_id[match(fam$anno, stock$anno)]
  )
  scrivi_csv(confronto_casa, "output/tabelle/famiglie_abitazioni.csv")

  dir.create("output/figure", recursive = TRUE, showWarnings = FALSE)
  grafico <- function(indicatore, nome, titolo, asse, nota, tipo = "o", limiti = NULL) {
    d <- annuali[annuali$indicatore == indicatore, ]
    png(file.path("output", "figure", paste0(nome, ".png")),
        width = 1600, height = 950, res = 170)
    on.exit(dev.off())
    par(mar = c(6, 7, 4, 2), mgp = c(4.6, 0.9, 0), las = 1)
    intervallo <- range(d$valore, na.rm = TRUE)
    if (!all(is.finite(intervallo))) intervallo <- c(0, 1)
    if (diff(intervallo) == 0) intervallo <- intervallo + c(-1, 1)
    if (!is.null(limiti)) intervallo <- limiti
    plot(NA, xlim = c(2015, 2025), ylim = intervallo, xlab = "",
         ylab = "", main = titolo, xaxt = "n", yaxt = "n", bty = "l")
    axis(1, at = seq(2015, 2025, 2))
    tacche <- axTicks(2)
    axis(2, at = tacche, labels = format(tacche, scientific = FALSE,
                                        big.mark = ".", decimal.mark = ","))
    mtext("Anno", side = 1, line = 2.6)
    mtext(asse, side = 2, line = 5.4, las = 0)
    abline(h = axTicks(2), col = "#E5E7EB", lwd = 0.7)
    territori <- unique(d$territorio)
    colori <- c("#176B75", "#C06032")
    for (i in seq_along(territori)) {
      g <- d[d$territorio == territori[i], ]
      # I valori NA interrompono la linea: nessuna interpolazione grafica.
      lines(g$anno, g$valore, type = tipo, pch = 16, lwd = 2, col = colori[i])
    }
    if (length(territori) > 1) {
      legend("topleft", legend = territori, col = colori, lty = 1, pch = 16, bty = "n")
    }
    mtext(nota, side = 1, line = 4.5, cex = 0.65)
  }
  grafico("residenti", "residenti", "Residenti - Comune di Modena", "Persone",
          "Fonte: documento locale, sezione 1; anagrafe al 31 dicembre.")
  grafico("eta_media", "eta_media", "Eta media - Comune di Modena", "Anni",
          "Fonte: documento locale, sezione 2; anagrafe a fine anno.")
  grafico("prezzo_vendita_richiesto", "prezzi_vendita",
          "Prezzi richiesti - Comune di Modena", "EUR per m2",
          "Fonte: appendice A del documento; Idealista. Media dei 12 indicatori mensili.")
  grafico("canone_affitto_richiesto", "canoni_affitto",
          "Canoni richiesti - Comune di Modena", "EUR per m2 al mese",
          "Fonte: appendice A del documento; Idealista. Abitazioni, non stanze.")
  grafico("reddito_medio", "redditi", "Reddito dichiarato - Comune di Modena",
          "EUR per soggetto",
          "Fonte: documento, sezione 7; SapereComune/MEF. Euro correnti; anno d'imposta.")
  grafico("pil_pro_capite", "pil", "PIL pro capite - Provincia di Modena e Italia",
          "EUR per abitante",
          "Fonte: documento, sezione 8.2; Invokely/Eurostat. Revisioni non sincronizzate.")
  grafico("famiglie", "famiglie", "Famiglie anagrafiche - Comune di Modena",
          "Famiglie", "Fonte: portale comunale, copia del 28/11/2026. Divergenze con A33d nelle note.")
  grafico("componenti_medi_famiglia", "componenti_famiglia",
          "Componenti medi per famiglia - Comune di Modena",
          "Persone per famiglia",
          "Fonte: portale comunale; precisione pubblicata di un decimale. 2015 non disponibile.",
          limiti = c(2, 2.4))
  grafico("studenti_lauree", "studenti_unimore",
          "Studenti UNIMORE - corsi con sede a Modena", "Studenti",
          "Fonte: documento iniziale; osservazioni eterogenee. Anno finale dell'a.a.; nessuna linea.",
          tipo = "p")
  grafico("studenti_fuori_provincia", "studenti_fuorisede",
          "Studenti residenti fuori provincia - corsi a Modena", "Studenti",
          "Fonte: documento iniziale. Anno finale dell'a.a.; include possibili pendolari.",
          tipo = "p")
  grafico("abitazioni_totali", "alloggi", "Abitazioni totali - Comune di Modena",
          "Abitazioni",
          "Fonti: CRESME/ISTAT (2019, 2021); ISTAT (2023). Archivi e procedure aggiornati nel 2023.",
          tipo = "p")
  grafico("abitazioni_non_occupate_residenti", "alloggi_non_occupati",
          "Abitazioni non occupate da residenti - Comune di Modena",
          "Abitazioni",
          "Fonti: CRESME/ISTAT; ISTAT 2023. Comprende vuote e occupate da non residenti; non solo sfitti.",
          tipo = "p")
  grafico("pil_totale_reale_var_pct", "pil_reale",
          "Crescita del PIL totale in volume - Italia", "Variazione percentuale",
          "Fonte: documento iniziale. Misura distinta dal PIL pro capite nominale.")

  # Un solo asse in conteggi: famiglie anagrafiche e abitazioni totali.
  local({
    png("output/figure/famiglie_abitazioni.png", width = 1600, height = 950, res = 170)
    on.exit(dev.off())
    par(mar = c(6, 7, 4, 2), mgp = c(4.6, 0.9, 0), las = 1)
    plot(NA, xlim = c(2015, 2025), ylim = c(80000, 100000), xlab = "", ylab = "",
         main = "Famiglie e abitazioni - Comune di Modena", xaxt = "n", yaxt = "n", bty = "l")
    axis(1, at = seq(2015, 2025, 2))
    axis(2, at = seq(80000, 100000, 5000),
         labels = format(seq(80000, 100000, 5000), big.mark = ".", decimal.mark = ",",
                         scientific = FALSE))
    mtext("Anno", side = 1, line = 2.6)
    mtext("Numero di famiglie / abitazioni", side = 2, line = 5.4, las = 0)
    abline(h = seq(80000, 100000, 5000), col = "#E5E7EB", lwd = 0.7)
    lines(fam$anno, fam$valore, type = "o", col = "#176B75", lwd = 2, pch = 16)
    punti <- stock[!is.na(stock$valore), ]
    cresme <- punti$fonte_id == "alloggi_cresme"
    points(punti$anno[cresme], punti$valore[cresme], pch = 17, col = "#C06032", cex = 1.3)
    points(punti$anno[!cresme], punti$valore[!cresme], pch = 15, col = "#7254A3", cex = 1.3)
    legend("topleft", c("Famiglie - Comune", "Abitazioni - CRESME/ISTAT",
                       "Abitazioni - ISTAT, archivi aggiornati"),
           col = c("#176B75", "#C06032", "#7254A3"), pch = c(16, 17, 15),
           lty = c(1, NA, NA), bty = "n", cex = 0.85)
    mtext("Abitazioni osservate nel 2019, 2021 e 2023; nessuna interpolazione. Non e una misura di offerta disponibile.",
          side = 1, line = 4.5, cex = 0.65)
  })

  capture.output(sessionInfo(), file = "output/sessionInfo.txt")
  message("Elaborazione completata: dataset, tabelle e 14 grafici in output/.")
})
