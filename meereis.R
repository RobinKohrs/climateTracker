# Meereis in Arktis und Antarktis: tägliche Ausdehnung
#
# Quelle: National Snow and Ice Data Center (NSIDC), Sea Ice Index, Version 4
#   https://nsidc.org/data/g02135/versions/4
#   Tageswerte:   .../<north|south>/daily/data/<N|S>_seaice_extent_daily_v4.0.csv
#   Klimatologie: .../<N|S>_seaice_extent_climatology_1981-2010_v4.0.csv
#
# Ausdehnung heißt: Fläche aller Rasterzellen, die zu mindestens 15 Prozent
# mit Eis bedeckt sind. Mittel und üblicher Bereich 1981–2010 rechnet das
# NSIDC selbst, hier wird nichts nachgerechnet.
#
# Nur Base R, damit der Workflow keine Pakete installieren muss.

base_url = "https://noaadata.apps.nsidc.org/NOAA/G02135"
output_dir = "output/meereis"

# Die Grafik zeigt das laufende Jahr und die zwei davor
jahre_im_bild = 2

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
  klima_url = sprintf("%s/%s/daily/data/%s_seaice_extent_climatology_1981-2010_v4.0.csv", base_url, ordner, kuerzel)

  # Zwei Kopfzeilen (Namen, Einheiten); die sechste Spalte listet nur Quelldateien
  eis_raw = read.csv(daten_url, skip = 2, header = FALSE, strip.white = TRUE)[1:5]
  names(eis_raw) = c("year", "month", "day", "extent", "missing")

  # Erste Zeile nennt nur den Zeitraum
  klima = read.csv(klima_url, skip = 1, strip.white = TRUE, check.names = FALSE)


  # Prüfen -------------------------------------------------------------------
  # Lieber abbrechen, als kaputte Daten in eine Live-Grafik zu schieben

  klima_spalten = c("DOY", "Average Extent", "10th", "90th")
  if (!all(klima_spalten %in% names(klima))) {
    stop(region, ": Spalten fehlen in der Klimatologie")
  }

  eis_raw$datum = as.Date(sprintf("%d-%02d-%02d", eis_raw$year, eis_raw$month, eis_raw$day))

  stopifnot(
    "Weniger Tage als erwartet" = nrow(eis_raw) > 15000,
    "Reihe beginnt nicht am 26.10.1978" = eis_raw$datum[1] == as.Date("1978-10-26"),
    "Datum nicht lesbar" = !anyNA(eis_raw$datum),
    "Tage doppelt oder nicht sortiert" = all(diff(eis_raw$datum) > 0),
    "Ausdehnung fehlt" = !anyNA(eis_raw$extent),
    "Ausdehnung außerhalb von 1 bis 25 Mio. km²" = all(eis_raw$extent > 1 & eis_raw$extent < 25),
    "Klimatologie hat nicht 366 Tage" = identical(as.integer(klima$DOY), 1:366),
    "Bereich der Klimatologie verdreht" = all(klima$`10th` < klima$`Average Extent` & klima$`Average Extent` < klima$`90th`)
  )


  # Aufbereiten --------------------------------------------------------------

  # An Tagen mit Datenlücken im Satellitenbild ist der Wert zu niedrig
  eis_raw$extent[eis_raw$missing > 0] = NA

  eis = data.frame(
    datum = eis_raw$datum,
    ausdehnung_mio_km2 = eis_raw$extent,
    tag_im_jahr = as.POSIXlt(eis_raw$datum)$yday + 1
  )
  zeile = match(eis$tag_im_jahr, klima$DOY)
  eis$mittel_1981_2010 = klima$`Average Extent`[zeile]
  eis$p10_1981_2010 = klima$`10th`[zeile]
  eis$p90_1981_2010 = klima$`90th`[zeile]

  gemessen = eis[!is.na(eis$ausdehnung_mio_km2), ]
  letzter = gemessen[nrow(gemessen), ]
  start = as.Date(sprintf("%d-01-01", as.integer(format(letzter$datum, "%Y")) - jahre_im_bild))
  im_bild = eis[eis$datum >= start, ]

  # Spaltennamen sind die Schlüssel der Linien im Chart, nicht umbenennen
  eis_datawrapper = data.frame(
    Datum = im_bild$datum,
    Ausdehnung = im_bild$ausdehnung_mio_km2,
    Mittel = im_bild$mittel_1981_2010,
    Unten = im_bild$p10_1981_2010,
    Oben = im_bild$p90_1981_2010
  )
  write.csv(
    eis_datawrapper, file.path(output_dir, paste0(region, "_datawrapper.csv")),
    row.names = FALSE, quote = FALSE, na = ""
  )


  # Anmerkung für Datawrapper ------------------------------------------------

  letzter_tag = paste0(
    as.integer(format(letzter$datum, "%d")), ". ",
    monate[as.integer(format(letzter$datum, "%m"))], " ", format(letzter$datum, "%Y")
  )
  note = paste0(
    "Letzter Messtag: <strong>", letzter_tag, "</strong>. Der übliche Bereich ",
    "umfasst die mittleren 80 Prozent der Werte, die an diesem Kalendertag ",
    "in den Jahren 1981 bis 2010 gemessen wurden."
  )
  writeLines(note, file.path(output_dir, paste0(region, "_note.txt")))

  message(
    region, ": ", nrow(eis), " Tage, letzter ", letzter_tag, " mit ",
    letzter$ausdehnung_mio_km2, " Mio. km² (Mittel 1981–2010: ",
    letzter$mittel_1981_2010, ")"
  )
}
