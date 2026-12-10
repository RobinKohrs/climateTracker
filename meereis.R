# Meereis in Arktis und Antarktis: tägliche Ausdehnung, ein Jahr pro Linie;
# der x-Bereich zeigt zwei Monate vor und nach dem letzten Messtag
#
# Quelle: National Snow and Ice Data Center (NSIDC), Sea Ice Index, Version 4
#   https://nsidc.org/data/g02135/versions/4
#   Tageswerte: .../<north|south>/daily/data/<N|S>_seaice_extent_daily_v4.0.csv
#
# Ausdehnung heißt: Fläche aller Rasterzellen, die zu mindestens 15 Prozent
# mit Eis bedeckt sind. Bis Juli 1987 gibt es nur jeden zweiten Tag einen Wert.
#
# Nur Base R, damit der Workflow keine Pakete installieren muss.

base_url = "https://noaadata.apps.nsidc.org/NOAA/G02135"
output_dir = "output/meereis"

regionen = list(
  arktis = list(ordner = "north", kuerzel = "N"),
  antarktis = list(ordner = "south", kuerzel = "S")
)

monate = c(
  "Jänner", "Februar", "März", "April", "Mai", "Juni",
  "Juli", "August", "September", "Oktober", "November", "Dezember"
)

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

for (region in names(regionen)) {
  ordner = regionen[[region]]$ordner
  kuerzel = regionen[[region]]$kuerzel
  daten_url = sprintf("%s/%s/daily/data/%s_seaice_extent_daily_v4.0.csv", base_url, ordner, kuerzel)

  # Zwei Kopfzeilen (Namen, Einheiten); die sechste Spalte listet nur Quelldateien
  eis_raw = read.csv(daten_url, skip = 2, header = FALSE, strip.white = TRUE)[1:5]
  names(eis_raw) = c("year", "month", "day", "extent", "missing")


  # Aufbereiten --------------------------------------------------------------

  eis_raw$datum = as.Date(sprintf("%d-%02d-%02d", eis_raw$year, eis_raw$month, eis_raw$day))

  # An Tagen mit Datenlücken im Satellitenbild ist der Wert zu niedrig
  eis_raw$extent[eis_raw$missing > 0] = NA

  gemessen = eis_raw[!is.na(eis_raw$extent), ]
  letzter = gemessen[nrow(gemessen), ]


  # Sichtbar: zwei Monate vor und nach dem letzten Messtag
  von = seq(letzter$datum, by = "-2 months", length.out = 2)[2]
  bis = seq(letzter$datum, by = "2 months", length.out = 2)[2]
  start_jahr = as.integer(format(von, "%Y"))


  # Zwei Musterjahre ---------------------------------------------------------

  # 2000 und 2001 hintereinander, jede Linie ist ein Jahr und das folgende:
  # So bleibt ein Ausschnitt über Neujahr eine durchgehende Linie.
  # Benannt nach dem Jahr, in dem der Ausschnitt beginnt.
  tage = seq(as.Date("2000-01-01"), as.Date("2001-12-31"), by = "day")
  eis_datawrapper = data.frame(Tag = tage)
  for (jahr in min(eis_raw$year):start_jahr) {
    jahr_damals = jahr + as.integer(format(tage, "%Y")) - 2000
    # 29. Februar im Nicht-Schaltjahr wird NA
    datum_damals = as.Date(paste0(jahr_damals, format(tage, "-%m-%d")))
    eis_datawrapper[[as.character(jahr)]] = eis_raw$extent[match(datum_damals, eis_raw$datum)]
  }

  write.csv(
    eis_datawrapper, file.path(output_dir, paste0(region, "_datawrapper.csv")),
    row.names = FALSE, quote = FALSE, na = ""
  )

  # x-Bereich auf den Musterjahren; ein 29. Februar 2001 wird zum 1. März
  bereich = as.POSIXlt(c(von, bis))
  bereich$year = bereich$year - (start_jahr - 2000)
  bereich = format(as.Date(bereich))
  x_bereich = sprintf('{"metadata": {"visualize": {"custom-range-x": ["%s", "%s"]}}}', bereich[1], bereich[2])
  writeLines(x_bereich, file.path(output_dir, paste0(region, "_x_bereich.json")))


  # Anmerkung für Datawrapper ------------------------------------------------

  letzter_tag = paste0(
    as.integer(format(letzter$datum, "%d")), ". ",
    monate[as.integer(format(letzter$datum, "%m"))], " ", format(letzter$datum, "%Y")
  )
  note = paste0("Letzter Messtag: <strong>", letzter_tag, "</strong>")
  writeLines(note, file.path(output_dir, paste0(region, "_note.txt")))
}
