# Luft und Meer in einer Grafik: Abweichung vom Mittel 1991–2020,
# jeweils über zwölf Monate gemittelt
#
# Quelle: Copernicus Climate Change Service (C3S), Reanalyse ERA5
#   https://pulse.climate.copernicus.eu/
#   Luft: .../csv/monthly/timeseries_era5_t2m_monthly_global.csv
#   Meer: .../csv/monthly/timeseries_era5_sst_monthly_60S-60N_ocean.csv
#
# Absolut liegen die Reihen sechs Grad auseinander (rund 15 und 21 Grad),
# vergleichbar sind nur die Abweichungen. Die Luftreihe gilt für die ganze
# Erde samt Land, die Meeresreihe für die Ozeane zwischen 60° Süd und
# 60° Nord und beginnt erst 1979.
#
# Das Mittel der letzten zwölf Monate bewegt sich jeden Monat und ist im
# Dezember das Kalenderjahr. Gewichtet nach Tagen je Monat, wie beim C3S:
# Die Dezemberwerte treffen dessen Jahreswerte auf 0,0001 Grad (geprüft
# am 30.11.2026 für alle Jahre).
#
# Nur Base R, damit der Workflow keine Pakete installieren muss.

base_url = "https://sites.ecmwf.int/data/climatepulse/timeseries/csv/monthly"
output_dir = "output/luft_und_meer"

reihen = list(
  Luft = list(datei = "timeseries_era5_t2m_monthly_global.csv", start = "1940-01-01"),
  Meer = list(datei = "timeseries_era5_sst_monthly_60S-60N_ocean.csv", start = "1979-01-01")
)

tage_im_monat = function(datum) {
  jahr = as.integer(format(datum, "%Y"))
  monat = as.integer(format(datum, "%m"))
  naechster = as.Date(sprintf("%d-%02d-01", ifelse(monat == 12, jahr + 1, jahr), ifelse(monat == 12, 1, monat + 1)))
  as.integer(naechster - datum)
}

# Mittel der zwölf Monate bis einschließlich des jeweiligen Monats
zwoelf_monate = function(wert, gewicht) {
  sapply(seq_along(wert), function(i) {
    if (i < 12) return(NA_real_)
    fenster = (i - 11):i
    sum(wert[fenster] * gewicht[fenster]) / sum(gewicht[fenster])
  })
}

gemittelt = list()

for (name in names(reihen)) {
  raw = read.csv(file.path(base_url, reihen[[name]]$datei), comment.char = "#")


  # Prüfen -------------------------------------------------------------------
  # Lieber abbrechen, als kaputte Daten in eine Live-Grafik zu schieben

  if (!all(c("date", "anom_1991_2020") %in% names(raw))) {
    stop(name, ": Spalten fehlen in der C3S-Datei")
  }

  datum = as.Date(raw$date)
  monate_seit_null = as.integer(format(datum, "%Y")) * 12 + as.integer(format(datum, "%m"))

  stopifnot(
    "Datum nicht lesbar" = !anyNA(datum),
    "Reihe beginnt nicht im erwarteten Monat" = datum[1] == as.Date(reihen[[name]]$start),
    "Weniger Monate als erwartet" = nrow(raw) > 500,
    "Lücke oder doppelter Monat" = all(diff(monate_seit_null) == 1),
    "Werte fehlen" = !anyNA(raw$anom_1991_2020),
    "Werte außerhalb von -2 bis +2 Grad" = all(abs(raw$anom_1991_2020) < 2)
  )

  gemittelt[[name]] = data.frame(
    Monat = datum,
    wert = round(zwoelf_monate(raw$anom_1991_2020, tage_im_monat(datum)), 3)
  )
  names(gemittelt[[name]])[2] = name
}


# Aufbereiten ----------------------------------------------------------------

# Nur Monate, die beide Reihen haben: ab Dezember 1979, bis zum letzten
# gemeinsamen Monat
beide = merge(gemittelt$Luft, gemittelt$Meer, by = "Monat")
beide = beide[!is.na(beide$Luft) & !is.na(beide$Meer), ]
beide = beide[order(beide$Monat), ]

letzter = beide$Monat[nrow(beide)]
neuester_in_quelle = max(gemittelt$Luft$Monat, gemittelt$Meer$Monat)

stopifnot(
  "Weniger gemeinsame Monate als erwartet" = nrow(beide) > 550,
  "Eine Reihe hinkt mehr als zwei Monate hinterher" = as.integer(neuester_in_quelle - letzter) < 70
)

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
# Spaltennamen sind die Schlüssel der Linien im Chart, nicht umbenennen
write.csv(beide, file.path(output_dir, "datawrapper_data.csv"), row.names = FALSE, quote = FALSE)


# Anmerkung für Datawrapper --------------------------------------------------

monate = c(
  "Jänner", "Februar", "März", "April", "Mai", "Juni",
  "Juli", "August", "September", "Oktober", "November", "Dezember"
)
stand = paste(monate[as.integer(format(letzter, "%m"))], format(letzter, "%Y"))

note = paste0(
  "Stand: Mittel der zwölf Monate bis <strong>", stand, "</strong>.",
  "<details><summary>Methodik</summary>",
  "Jeder Punkt zeigt das Mittel der zwölf Monate bis zum genannten Monat, ",
  "im Dezember also das Kalenderjahr. Die Luftreihe gilt für die ganze Erde ",
  "samt Land, die Meeresreihe für die <strong>Ozeane zwischen 60 Grad ",
  "südlicher und 60 Grad nördlicher Breite</strong>. Beide stammen aus der ",
  "Reanalyse ERA5 des Copernicus-Klimadienstes.</details>"
)
writeLines(note, file.path(output_dir, "datawrapper_note.txt"))

message(
  "Luft und Meer geschrieben: ", nrow(beide), " Monate bis ", stand,
  ", Luft ", beide$Luft[nrow(beide)], ", Meer ", beide$Meer[nrow(beide)]
)
