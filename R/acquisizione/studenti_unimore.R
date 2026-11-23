# La sede del corso deve essere nel Comune di Modena.
# Non sommare ai dati comunali il post-laurea dell'intero ateneo.
local({
  source("R/funzioni.R", local = TRUE, encoding = "UTF-8")
  d <- leggi_tabella("### 5.1 Tabella", 8)
  indicatori <- c("studenti_lauree", "studenti_dottorato",
                  "studenti_specializzazione", "studenti_master",
                  "studenti_totale_richiesto")
  parti <- lapply(seq_along(indicatori), function(i) {
    valori <- numero_it(d[[i + 2L]])
    note <- paste(d$V8, "Serie non armonizzata; copertura post-laurea assente.")
    if (i > 1L) note <- paste(note, "Conteggio comunale non reperito.")
    dati <- serie(indicatori[i], d$V1, valori, "studenti",
                  fonte_riga(d$V8), periodo = d$V2,
                  tipo_periodo = "anno_accademico", note = note)
    if (i == 1L) {
      dati$stato_dato[dati$anno == 2017] <- "discrepanza_segnalata"
      dati$note[dati$anno == 2017] <- paste(
        dati$note[dati$anno == 2017],
        "Totale pubblicato 14676; componenti 14658. Conservato il totale.")
      dati$stato_dato[dati$anno == 2019] <- "attribuzione_inferita"
    }
    dati
  })
  salva_argomento(do.call(rbind, parti), "studenti_unimore")
})
