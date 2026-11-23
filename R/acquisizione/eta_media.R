# Eta media: conservare la precisione e le scelte tra fonti del documento.
local({
  source("R/funzioni.R", local = TRUE, encoding = "UTF-8")
  d <- leggi_tabella("## 2. Et", 3)
  dati <- serie("eta_media", d$V1, numero_it(d$V2), "anni",
                fonte_riga(d$V3), note = "Popolazione anagrafica a fine anno.")
  selezione <- dati$anno %in% c(2017, 2019, 2021)
  dati$note[selezione] <- paste(
    "Adottato il DUP; valore diverso dal portale sintetico.",
    "La causa della discrepanza non e documentata.")
  salva_argomento(dati, "eta_media")
})
