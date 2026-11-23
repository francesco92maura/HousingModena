# Residenti anagrafici al 31 dicembre; non popolazione censuaria ISTAT.
# Sostituire qui l'importazione locale quando sara acquisita la fonte primaria.
local({
  source("R/funzioni.R", local = TRUE, encoding = "UTF-8")
  d <- leggi_tabella("## 1. Numero", 3)
  dati <- serie("residenti", d$V1, numero_it(d$V2), "persone",
                fonte_riga(d$V3), note = "Anagrafe comunale al 31 dicembre.")
  dati$note[dati$anno == 2024] <- paste(
    "184140: revisione riportata nella monografia 2025;",
    "il precedente annuario riportava 184100.")
  salva_argomento(dati, "residenti")
})
