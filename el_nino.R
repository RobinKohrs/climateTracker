# El Niño und La Niña: relativer Niño-Index (RONI)
#
# Quelle: NOAA Climate Prediction Center
#   https://www.cpc.ncep.noaa.gov/products/analysis_monitoring/enso/roni/
#   Datei: https://www.cpc.ncep.noaa.gov/data/indices/RONI.ascii.txt
#
# Seit 1. Februar 2026 bestimmt die NOAA El Niño und La Niña offiziell mit
# dem RONI (Public Information Statement 26-05), nicht mehr mit dem ONI:
# Abweichung der Wassertemperatur in der Region Niño 3.4 (5° Nord bis 5° Süd,
# 120° bis 170° West) minus Abweichung aller Tropenmeere (20° Nord bis
# 20° Süd), gemittelt über drei Monate. Der alte ONI liegt wegen der
# Erwärmung der Meere inzwischen deutlich höher (Herbst 2026: 2,46 statt 1,97).
#
# Nur Base R, damit der Workflow keine Pakete installieren muss.

source_url = "https://www.cpc.ncep.noaa.gov/data/indices/RONI.ascii.txt"
output_dir = "output/el_nino"

roni_raw = read.table(source_url, header = TRUE)

# Die Kürzel stehen für drei Monate, z. B. ASO = August bis Oktober.
# Die Position im Vektor ist der mittlere Monat.
saisons = c("DJF", "JFM", "FMA", "MAM", "AMJ", "MJJ", "JJA", "JAS", "ASO", "SON", "OND", "NDJ")


# Prüfen ---------------------------------------------------------------------
# Lieber abbrechen, als kaputte Daten in eine Live-Grafik zu schieben

stopifnot(
  "Spalten anders als erwartet" = identical(names(roni_raw), c("SEAS", "YR", "ANOM")),
  "Unbekanntes Kürzel für den Zeitraum" = all(roni_raw$SEAS %in% saisons)
)

mittlerer_monat = match(roni_raw$SEAS, saisons)
monate_seit_null = roni_raw$YR * 12 + mittlerer_monat

stopifnot(
  "Weniger Zeiträume als erwartet" = nrow(roni_raw) > 900,
  "Reihe beginnt nicht mit DJF 1950" = roni_raw$SEAS[1] == "DJF" && roni_raw$YR[1] == 1950,
  "Lücke oder doppelter Zeitraum" = all(diff(monate_seit_null) == 1),
  "Werte fehlen" = !anyNA(roni_raw$ANOM),
  "Werte außerhalb von -4 bis +4 Grad" = all(abs(roni_raw$ANOM) < 4)
)


# Aufbereiten ----------------------------------------------------------------

roni = data.frame(
  # NOAA zählt jeden Zeitraum zum Jahr seines mittleren Monats
  datum = as.Date(sprintf("%d-%02d-15", roni_raw$YR, mittlerer_monat)),
  zeitraum = roni_raw$SEAS,
  jahr = roni_raw$YR,
  abweichung_grad = roni_raw$ANOM
)

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
write.csv(roni, file.path(output_dir, "roni_dreimonatsmittel.csv"), row.names = FALSE)

# Spaltennamen sind die Schlüssel der Linien im Chart, nicht umbenennen
roni_datawrapper = data.frame(Datum = roni$datum, Index = roni$abweichung_grad)
write.csv(roni_datawrapper, file.path(output_dir, "datawrapper_data.csv"), row.names = FALSE, quote = FALSE)


# Anmerkung für Datawrapper --------------------------------------------------

monate = c(
  "Jänner", "Februar", "März", "April", "Mai", "Juni",
  "Juli", "August", "September", "Oktober", "November", "Dezember"
)

# "August bis Oktober 2026", über den Jahreswechsel "Dezember 2026 bis Februar 2027"
zeitraum_text = function(mitte, jahr) {
  start = (mitte - 2) %% 12 + 1
  ende = mitte %% 12 + 1
  start_jahr = if (mitte == 1) jahr - 1 else jahr
  ende_jahr = if (mitte == 12) jahr + 1 else jahr
  if (start_jahr == ende_jahr) {
    paste(monate[start], "bis", monate[ende], jahr)
  } else {
    paste(monate[start], start_jahr, "bis", monate[ende], ende_jahr)
  }
}

letzter = nrow(roni)
letzter_zeitraum = zeitraum_text(mittlerer_monat[letzter], roni$jahr[letzter])

note = paste0(
  "Letzter Wert: Mittel der Monate <strong>", letzter_zeitraum, "</strong>.",
  "<details><summary>Methodik</summary>",
  "Die Grafik zeigt den relativen Niño-Index, mit dem die US-Wetterbehörde ",
  "NOAA seit Februar 2026 El Niño und La Niña bestimmt. Er vergleicht die ",
  "Wassertemperatur im zentralen Pazifik am Äquator mit jener aller ",
  "Tropenmeere, <strong>die allgemeine Erwärmung der Meere ist also ",
  "herausgerechnet</strong>. Von El Niño spricht die NOAA, wenn der Wert ",
  "fünfmal in Folge über +0,5 Grad liegt, von La Niña bei unter −0,5 Grad. ",
  "Die jüngsten Werte können sich noch leicht ändern.</details>"
)
writeLines(note, file.path(output_dir, "datawrapper_note.txt"))

message(
  "RONI geschrieben: ", nrow(roni), " Zeiträume, letzter ", letzter_zeitraum,
  " mit ", roni$abweichung_grad[letzter], " Grad"
)
