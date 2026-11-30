# Methan in der Luft: globales Monatsmittel
#
# Quelle: NOAA Global Monitoring Laboratory (Lan, Thoning & Dlugokencky),
#   "Trends in Atmospheric Methane"
#   https://gml.noaa.gov/ccgg/trends_ch4/
#   Datei: https://gml.noaa.gov/webdata/ccgg/trends/ch4/ch4_mm_gl.csv
#
# Anders als die Keeling-Kurve (eine Station) ist das ein weltweites Mittel
# aus dem Messnetz der NOAA. Es erscheint mit etwa drei Monaten Verzug.
#
# Nur Base R, damit der Workflow keine Pakete installieren muss.

source_url = "https://gml.noaa.gov/webdata/ccgg/trends/ch4/ch4_mm_gl.csv"
output_dir = "output/methan"

ch4_raw = read.csv(source_url, comment.char = "#", check.names = FALSE)


# Prüfen ---------------------------------------------------------------------
# Lieber abbrechen, als kaputte Daten in eine Live-Grafik zu schieben

expected_columns = c("year", "month", "average", "trend")
missing_columns = setdiff(expected_columns, names(ch4_raw))
if (length(missing_columns) > 0) {
  stop("Spalten fehlen in der NOAA-Datei: ", paste(missing_columns, collapse = ", "))
}

stopifnot(
  "Weniger Monate als erwartet" = nrow(ch4_raw) > 500,
  "Reihe beginnt nicht im Juli 1983" = ch4_raw$year[1] == 1983 && ch4_raw$month[1] == 7,
  "Lücke oder doppelter Monat" = all(diff(ch4_raw$year * 12 + ch4_raw$month) == 1),
  "Monatsmittel fehlen" = !anyNA(ch4_raw$average),
  # Fehlwerte codiert NOAA negativ (-9.99), die dürfen nur bei der Unsicherheit stehen
  "Werte außerhalb von 1500–2500 ppb" = all(ch4_raw$average > 1500 & ch4_raw$average < 2500),
  "Trend außerhalb von 1500–2500 ppb" = all(ch4_raw$trend > 1500 & ch4_raw$trend < 2500)
)


# Aufbereiten ----------------------------------------------------------------

ch4 = data.frame(
  datum = as.Date(sprintf("%d-%02d-15", ch4_raw$year, ch4_raw$month)),
  monatsmittel_ppb = ch4_raw$average,
  saisonbereinigt_ppb = ch4_raw$trend
)

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
write.csv(ch4, file.path(output_dir, "ch4_global_monthly.csv"), row.names = FALSE)

# Spaltennamen sind die Schlüssel der Linien im Chart, nicht umbenennen.
# Nur die Messwerte: Die Jahreszacken sind bei Methan klein genug.
ch4_datawrapper = data.frame(Datum = ch4$datum, Methan = ch4$monatsmittel_ppb)
write.csv(ch4_datawrapper, file.path(output_dir, "datawrapper_data.csv"), row.names = FALSE, quote = FALSE)


# Anmerkung für Datawrapper --------------------------------------------------

monate = c(
  "Jänner", "Februar", "März", "April", "Mai", "Juni",
  "Juli", "August", "September", "Oktober", "November", "Dezember"
)
letzte_zeile = ch4_raw[nrow(ch4_raw), ]

note = paste0(
  "Letzter Messwert: <strong>", monate[letzte_zeile$month], " ",
  letzte_zeile$year, "</strong>. Die Werte der jüngsten Monate sind ",
  "vorläufig, die NOAA korrigiert sie noch leicht."
)
writeLines(note, file.path(output_dir, "datawrapper_note.txt"))

message(
  "Methan-Daten geschrieben: ", nrow(ch4), " Monate, letzter Wert ",
  letzte_zeile$average, " ppb im ", monate[letzte_zeile$month], " ", letzte_zeile$year
)
