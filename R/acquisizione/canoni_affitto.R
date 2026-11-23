# Canoni richiesti per abitazioni, non canoni pagati o affitti di stanze.
local({
  source("R/funzioni.R", local = TRUE, encoding = "UTF-8")
  d <- leggi_tabella("## Appendice A.", 3)
  dati <- serie(
    "canone_affitto_richiesto", substr(d$V1, 1, 4), numero_it(d$V3),
    "EUR/m2/mese", "idealista-affitti", periodo = d$V1, tipo_periodo = "mese",
    note = paste("Indicatore di offerta residenziale, case e appartamenti.",
                 "Trascrizione dello storico consultato il 20/11/2026;",
                 "revisione retroattiva delle locazioni temporanee.")
  )
  salva_argomento(dati, "canoni_affitto")
})
