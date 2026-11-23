# Prezzi richiesti, non prezzi effettivi dei rogiti.
# Si importano i mesi: la media annuale viene calcolata da 02_elabora.R.
local({
  source("R/funzioni.R", local = TRUE, encoding = "UTF-8")
  d <- leggi_tabella("## Appendice A.", 3)
  dati <- serie(
    "prezzo_vendita_richiesto", substr(d$V1, 1, 4), numero_it(d$V2),
    "EUR/m2", "idealista-vendite", periodo = d$V1, tipo_periodo = "mese",
    note = paste("Indicatore di offerta residenziale, case e appartamenti.",
                 "Trascrizione dello storico consultato il 20/11/2026;",
                 "metodologia 2026 applicata retroattivamente.")
  )
  salva_argomento(dati, "prezzi_vendita")
})
