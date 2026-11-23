# Il conteggio disponibile riguarda i residenti fuori provincia.
# Include possibili pendolari; non misura chi affitta una casa a Modena.
local({
  source("R/funzioni.R", local = TRUE, encoding = "UTF-8")
  d <- leggi_tabella("### 6.1 Tabella", 5)
  disponibili <- serie(
    "studenti_fuori_provincia", d$V1, numero_it(d$V3), "studenti",
    fonte_riga(d$V5), periodo = d$V2, tipo_periodo = "anno_accademico",
    note = paste(d$V5, "Residenza fuori provincia; post-laurea non coperto.")
  )
  disponibili$stato_dato[disponibili$anno == 2019] <- "attribuzione_inferita"
  totale <- serie(
    "fuorisede_totale_richiesto", d$V1, numero_it(d$V4), "studenti",
    fonte_riga(d$V5), periodo = d$V2, tipo_periodo = "anno_accademico",
    note = paste("Totale comunale incluso post-laurea non disponibile.", d$V5)
  )
  salva_argomento(rbind(disponibili, totale), "studenti_fuorisede")
})
