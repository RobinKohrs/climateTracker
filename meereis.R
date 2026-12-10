# Meereis in Arktis und Antarktis: tägliche Ausdehnung, ein Jahr pro Linie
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


  # Prüfen -------------------------------------------------------------------
  # Lieber abbrechen, als kaputte Daten in eine Live-Grafik zu schieben

  eis_raw$datum = as.Date(sprintf("%d-%02d-%02d", eis_raw$year, eis_raw$month, eis_raw$day))

  stopifnot(
    "Weniger Tage als erwartet" = nrow(eis_raw) > 15000,
    "Reihe beginnt nicht am 26.10.1978" = eis_raw$datum[1] == as.Date("1978-10-26"),
    "Datum nicht lesbar" = !anyNA(eis_raw$datum),
    "Tage doppelt oder nicht sortiert" = all(diff(eis_raw$datum) > 0),
    "Ausdehnung fehlt" = !anyNA(eis_raw$extent),
    "Ausdehnung außerhalb von 1 bis 25 Mio. km²" = all(eis_raw$extent > 1 & eis_raw$extent < 25)
  )


  # Aufbereiten --------------------------------------------------------------

  # An Tagen mit Datenlücken im Satellitenbild ist der Wert zu niedrig
  eis_raw$extent[eis_raw$missing > 0] = NA

  # Alle Jahre auf ein Musterjahr gelegt, wie bei den Temperaturgrafiken
  eis = data.frame(
    tag = as.Date(paste0("2000-", format(eis_raw$datum, "%m-%d"))),
    jahr = format(eis_raw$datum, "%Y"),
    ausdehnung = eis_raw$extent
  )

  # Eine Zeile pro Kalendertag, eine Spalte pro Jahr; Spaltennamen sind die Linien im Chart
  tage = seq(as.Date("2000-01-01"), as.Date("2000-12-31"), by = "day")
  eis_datawrapper = data.frame(Tag = tage)
  for (jahr in unique(eis$jahr)) {
    im_jahr = eis[eis$jahr == jahr, ]
    eis_datawrapper[[jahr]] = im_jahr$ausdehnung[match(tage, im_jahr$tag)]
  }

  write.csv(
    eis_datawrapper, file.path(output_dir, paste0(region, "_datawrapper.csv")),
    row.names = FALSE, quote = FALSE, na = ""
  )


  # Anmerkung für Datawrapper ------------------------------------------------

  gemessen = eis_raw[!is.na(eis_raw$extent), ]
  letzter = gemessen[nrow(gemessen), ]
  letzter_tag = paste0(
    as.integer(format(letzter$datum, "%d")), ". ",
    monate[as.integer(format(letzter$datum, "%m"))], " ", format(letzter$datum, "%Y")
  )
  note = paste0("Letzter Messtag: <strong>", letzter_tag, "</strong>")
  writeLines(note, file.path(output_dir, paste0(region, "_note.txt")))

  message(region, ": ", nrow(eis_raw), " Tage, letzter ", letzter_tag, " mit ", letzter$extent, " Mio. km²")
}
