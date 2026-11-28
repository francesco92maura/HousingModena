# Punto di ingresso per tutti gli argomenti.
# Per aggiornare una sola sezione:
# source("R/acquisizione/redditi.R", encoding = "UTF-8")
# Legge il documento in note/ e gli originali conservati in data/raw/.
# Non richiede Internet e non sovrascrive le copie delle fonti.

local({
  source("R/funzioni.R", local = TRUE, encoding = "UTF-8")
  for (argomento in argomenti) {
    source(file.path("R", "acquisizione", paste0(argomento, ".R")),
           local = new.env(parent = globalenv()), encoding = "UTF-8")
  }
  message("Importazione completata. Ora esegui R/02_elabora.R o il render Quarto.")
})
