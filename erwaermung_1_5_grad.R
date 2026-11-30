# Wie nah die Welt an 1,5 Grad ist: Monatswerte und 30-Jahres-Trend
#
# Quelle: Copernicus Climate Change Service (C3S), Reanalyse ERA5,
#   globale Monatsmittel der Lufttemperatur in zwei Metern Höhe
#   https://pulse.climate.copernicus.eu/
#   Datei: https://sites.ecmwf.int/data/climatepulse/timeseries/csv/monthly/timeseries_era5_t2m_monthly_global.csv
#
# Der Trend folgt dem "Global Temperature Trend Monitor" des C3S
#   https://apps.climate.copernicus.eu/global-temperature-trend-monitor/
# Eine Gerade durch die letzten 30 Jahre, ihr Endpunkt gilt als aktuelle
# Erwärmung. Wie der Monitor rechnet der Trend mit der Abweichung von
# 1991–2020 plus 0,88 Grad. Geprüft am Stand August 2026: Monitor 1,44 Grad
# und Jänner 2029, dieses Skript 1,435 Grad und Jänner 2029.
#
# Die Monatswerte in der Grafik sind dagegen die Spalte anom_1850_1900,
# also die Zahlen, die das C3S in seinen Monatsberichten nennt.
#
# Nur Base R, damit der Workflow keine Pakete installieren muss.

source_url = "https://sites.ecmwf.int/data/climatepulse/timeseries/csv/monthly/timeseries_era5_t2m_monthly_global.csv"
output_dir = "output/erwaermung"

grenze = 1.5
# So viel wärmer war 1991–2020 als 1850–1900 (C3S)
versatz_vorindustriell = 0.88
trend_monate = 360
erstes_jahr_im_bild = 1970

era5_raw = read.csv(source_url, comment.char = "#")


# Prüfen ---------------------------------------------------------------------
# Lieber abbrechen, als kaputte Daten in eine Live-Grafik zu schieben

expected_columns = c("date", "anom_1991_2020", "anom_1850_1900")
missing_columns = setdiff(expected_columns, names(era5_raw))
if (length(missing_columns) > 0) {
  stop("Spalten fehlen in der C3S-Datei: ", paste(missing_columns, collapse = ", "))
}

datum = as.Date(era5_raw$date)
jahr = as.integer(format(datum, "%Y"))
monat = as.integer(format(datum, "%m"))

stopifnot(
  "Datum nicht lesbar" = !anyNA(datum),
  "Weniger Monate als erwartet" = nrow(era5_raw) > 1000,
  "Reihe beginnt nicht im Jänner 1940" = jahr[1] == 1940 && monat[1] == 1,
  "Lücke oder doppelter Monat" = all(diff(jahr * 12 + monat) == 1),
  "Werte fehlen" = !anyNA(era5_raw$anom_1991_2020) && !anyNA(era5_raw$anom_1850_1900),
  "Werte außerhalb von -1 bis +3 Grad" = all(era5_raw$anom_1850_1900 > -1 & era5_raw$anom_1850_1900 < 3)
)


# Trend der letzten 30 Jahre -------------------------------------------------

n = nrow(era5_raw)
# Monatsmitte in Jahren, z. B. 2026,79 für Oktober 2026
zeit = jahr + (monat - 0.5) / 12
im_fenster = (n - trend_monate + 1):n

fit = lm(wert ~ zeit, data = data.frame(
  wert = era5_raw$anom_1991_2020[im_fenster] + versatz_vorindustriell,
  zeit = zeit[im_fenster]
))
achsenabschnitt = unname(coef(fit)[1])
steigung = unname(coef(fit)[2])

trendlinie = achsenabschnitt + steigung * zeit[im_fenster]
niveau = trendlinie[trend_monate]

stopifnot(
  "Trend unplausibel" = steigung > 0 && steigung < 0.1,
  "Aktuelle Erwärmung unplausibel" = niveau > 1 && niveau < 2.5
)

# Wann die Gerade die Grenze kreuzt, wenn sie so weiterläuft. Steht nur in
# der Anmerkung: Im Bild wäre das Stück zu kurz, um es zu sehen.
schon_erreicht = niveau >= grenze
monate_voraus = if (schon_erreicht) 0 else min(ceiling((grenze - niveau) / (steigung / 12)), 180)
erreicht_in_15_jahren = !schon_erreicht && niveau + monate_voraus * steigung / 12 >= grenze


# Aufbereiten ----------------------------------------------------------------

# n-ter Monat nach dem Startdatum, als Monatserster
monat_spaeter = function(start, k) {
  monate = as.integer(format(start, "%Y")) * 12 + as.integer(format(start, "%m")) - 1 + k
  as.Date(sprintf("%d-%02d-01", monate %/% 12, monate %% 12 + 1))
}

# Spaltennamen sind die Schlüssel der Linien im Chart, nicht umbenennen
erwaermung_datawrapper = data.frame(
  Monat = datum,
  Monatswert = round(era5_raw$anom_1850_1900, 2),
  Trend = NA_real_
)
erwaermung_datawrapper$Trend[im_fenster] = round(trendlinie, 3)
erwaermung_datawrapper = erwaermung_datawrapper[jahr >= erstes_jahr_im_bild, ]

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
write.csv(
  erwaermung_datawrapper, file.path(output_dir, "datawrapper_data.csv"),
  row.names = FALSE, quote = FALSE, na = ""
)


# Anmerkung für Datawrapper --------------------------------------------------

monate = c(
  "Jänner", "Februar", "März", "April", "Mai", "Juni",
  "Juli", "August", "September", "Oktober", "November", "Dezember"
)
komma = function(x, stellen) format(round(x, stellen), nsmall = stellen, decimal.mark = ",")

stand = paste(monate[monat[n]], jahr[n])

# Auf den Monat genau wäre zu viel versprochen: Kleine Änderungen an den
# Daten verschieben den Schnittpunkt um ein, zwei Monate
if (schon_erreicht) {
  ausblick = paste0("Er liegt damit über der Grenze von ", komma(grenze, 1), " Grad.")
} else if (erreicht_in_15_jahren) {
  ziel = monat_spaeter(datum[n], monate_voraus)
  jahresdrittel = c("Anfang", "Mitte", "Ende")[(as.integer(format(ziel, "%m")) - 1) %/% 4 + 1]
  ausblick = paste0(
    "Setzt er sich fort, wären ", komma(grenze, 1), " Grad <strong>",
    jahresdrittel, " ", format(ziel, "%Y"), "</strong> erreicht."
  )
} else {
  ausblick = paste0("Setzt er sich fort, wären ", komma(grenze, 1), " Grad in frühestens 15 Jahren erreicht.")
}

note = paste0(
  "Stand: <strong>", stand, "</strong>. Der Trend der vergangenen 30 Jahre ",
  "liegt bei <strong>", komma(niveau, 2), " Grad</strong>. ", ausblick,
  "<details><summary>Methodik</summary>",
  "Das Pariser Abkommen meint mit 1,5 Grad die Erwärmung über viele Jahre, ",
  "<strong>nicht einzelne Monate oder Jahre</strong>. Ein einheitliches Maß ",
  "dafür gibt es nicht. Die Grafik folgt dem Copernicus-Klimadienst: Sie ",
  "legt eine Gerade durch die vergangenen 30 Jahre und liest an deren Ende ",
  "die aktuelle Erwärmung ab. Wann 1,5 Grad erreicht wären, ist keine ",
  "Prognose, sondern zeigt nur, wohin der bisherige Trend führt.</details>"
)
writeLines(note, file.path(output_dir, "datawrapper_note.txt"))

message(
  "Erwärmung geschrieben: Stand ", stand, ", Trend ", round(niveau, 3),
  " Grad, ", round(steigung * 10, 3), " Grad pro Jahrzehnt, bis ",
  komma(grenze, 1), " Grad noch ", monate_voraus, " Monate"
)
