# Provincia e Italia: stessa misura nominale, revisioni non sincronizzate.
# Le stime comunali/provinciali sono serie distinte e non colmano lacune.
local({
  source("R/funzioni.R", local = TRUE, encoding = "UTF-8")
  d <- leggi_tabella("### 8.2 Serie", 5)
  mo <- serie(
    "pil_pro_capite", d$V1, numero_it(d$V2), "EUR/abitante", "pil-mo-tavola",
    "Provincia di Modena", "provincia", "ITH54",
    note = paste("Euro correnti; ripubblicazione Invokely di Eurostat.",
                 "Versione provinciale 10/02/2026; arrotondamento a 100 EUR.",
                 "2024-2025 mancanti nel documento.")
  )
  it <- serie(
    "pil_pro_capite", d$V1, numero_it(d$V3), "EUR/abitante", "pil-it-tavola",
    "Italia", "paese", "IT",
    note = paste("Euro correnti; ripubblicazione Invokely di Eurostat.",
                 "Versione nazionale 07/10/2026; arrotondamento a 10 EUR.")
  )
  it$stato_dato[it$anno == 2025] <- "provvisorio"
  r <- leggi_tabella("### 8.3 Variazioni", 5)
  reale <- serie(
    "pil_totale_reale_var_pct", r$V1, numero_it(r$V4), "percento",
    "pil-reale-tavola", "Italia", "paese", "IT",
    note = "Variazione annua del PIL totale in volume, non del PIL pro capite."
  )
  c <- leggi_tabella("### 8.1 Il dato", 5)
  valore_comune <- rep(NA_real_, 11)
  valore_comune[match(as.integer(c$V2), 2015:2025)] <- numero_it(c$V3)
  comune <- serie(
    "pil_pro_capite_stima", 2015:2025, valore_comune, "EUR/abitante",
    "pil-svimez", note = paste("Stima SVIMEZ 2022; non serie ufficiale comunale.",
                               "Nessuna stima per gli altri anni.")
  )
  comune$stato_dato[comune$anno == 2022] <- "stima"
  s <- leggi_tabella("### 8.4 Una stima", 4)
  stima_mo <- rep(NA_real_, 11)
  stima_mo[match(as.integer(s$V2[1]), 2015:2025)] <- numero_it(s$V3[1])
  locale <- serie(
    "pil_totale_reale_stima_var_pct", 2015:2025, stima_mo, "percento",
    "pil-prometeia", "Provincia di Modena", "provincia", "ITH54",
    note = paste("Stima Prometeia ottobre 2026 del PIL totale in volume 2025.",
                 "Non sostituisce i livelli mancanti del PIL pro capite.")
  )
  locale$stato_dato[locale$anno == 2025] <- "stima"
  salva_argomento(rbind(mo, it, reale, comune, locale), "pil")
})
