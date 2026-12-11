# Zeigt, was an den Grafiken im Ordner noch offen ist:
# Titel-Platzhalter, nicht veröffentlicht, kein Skript.
# Starten mit: LC_ALL=en_US.UTF-8 Rscript R/dw_status.R
devtools::load_all("/Users/rk/projects/personal/r/dw")

api_key <- dw_key_dst()

# ClimateTracker und seine Unterordner nach Thema, ohne _archive
ordner <- c(
  ClimateTracker = 287864,
  Temperatur = 467771,
  Meereis = 467772,
  Treibhausgase = 467773,
  `El Niño` = 467774
)

for (name in names(ordner)) {
  status <- dw_status(ordner[[name]], api_key)
  if (is.null(status)) next
  cat("\n", name, "\n", sep = "")
  print(status)
}
