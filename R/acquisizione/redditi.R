# Fonte di lettura nel documento: SapereComune, ripubblicazione MEF.
# I file primari MEF devono ancora essere acquisiti e verificati.
local({
  source("R/funzioni.R", local = TRUE, encoding = "UTF-8")
  d <- leggi_tabella("## 7. Reddito", 5)
  indicatori <- c("reddito_medio", "soggetti_reddito_complessivo",
                  "reddito_complessivo")
  unita <- c("EUR/soggetto", "soggetti", "EUR")
  parti <- lapply(seq_along(indicatori), function(i) {
    serie(
      indicatori[i], d$V1, numero_it(d[[i + 1L]]), unita[i],
      fonte_riga(d$V5), tipo_periodo = "anno_imposta",
      note = paste("Reddito complessivo al lordo IRPEF; frequenza dei soggetti",
                   "con reddito complessivo diverso da zero, inclusi negativi.",
                   "Non coincide con contribuenti totali o tutti i residenti.",
                   "2025 non disponibile nel documento.")
    )
  })
  salva_argomento(do.call(rbind, parti), "redditi")
})
