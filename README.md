# Klimagrafiken, die sich selbst aktualisieren

Datawrapper-Grafiken zu den wichtigsten Kennzahlen des Weltklimas. GitHub Actions holt die Daten, prüft sie und veröffentlicht die Grafiken neu. Einmal in einen Artikel eingebettet, bleiben sie aktuell.

## Die Grafiken

| Grafik | Chart | Quelle | Daten | Stil | Workflow | Neue Daten |
|---|---|---|---|---|---|---|
| Lufttemperatur der Erde pro Tag | [4yT7h](https://app.datawrapper.de/chart/4yT7h/) | ERA5, Copernicus Climate Pulse | `daily_global_anomalies.R` | `R/dw_tageskurven.R` | `daily_global_anomalies.yaml` | täglich |
| Lufttemperatur, Abweichung pro Tag | [yOtYK](https://app.datawrapper.de/chart/yOtYK/) | ERA5, Copernicus Climate Pulse | `daily_global_anomalies.R` | `R/dw_tageskurven.R` | `daily_global_anomalies.yaml` | täglich |
| Meeresoberfläche pro Tag | [EsGwu](https://app.datawrapper.de/chart/EsGwu/) | ERA5, Copernicus Climate Pulse | `daily_sst.R` | `R/dw_tageskurven.R` | `sea_surface.yaml` | täglich |
| Meeresoberfläche, Abweichung pro Tag | [CFvbL](https://app.datawrapper.de/chart/CFvbL/) | ERA5, Copernicus Climate Pulse | `daily_sst.R` | `R/dw_tageskurven.R` | `sea_surface.yaml` | täglich |
| Jahresmittel in sechs Datensätzen | [OAVPA](https://app.datawrapper.de/chart/OAVPA/) | Met Office | `different_models_global_temp.R` | `R/dw_global_temp_modelle.R` | `global_temp.yaml` | monatlich |
| CO₂ am Mauna Loa | [NG0V1](https://app.datawrapper.de/chart/NG0V1/) | NOAA | `co2_keeling.R` | `R/dw_co2_keeling_kurve.R`, Tooltip in `R/dw_tooltip_datum.R` | `co2_keeling.yaml` | monatlich |
| El Niño und La Niña | [Dk5pT](https://app.datawrapper.de/chart/Dk5pT/) | NOAA | `el_nino.R` | `R/dw_el_nino.R` | `el_nino.yaml` | monatlich |
| Meereis Arktis | [ilzgs](https://app.datawrapper.de/chart/ilzgs/) | NSIDC | `meereis.R` | `R/dw_tageskurven.R` | `meereis.yaml` | täglich |
| Meereis Antarktis | [JBqMd](https://app.datawrapper.de/chart/JBqMd/) | NSIDC | `meereis.R` | `R/dw_tageskurven.R` | `meereis.yaml` | täglich |
| Methan | [wulBt](https://app.datawrapper.de/chart/wulBt/) | NOAA | `methan.R` | `R/dw_methan.R` | `methan.yaml` | monatlich |
| Abstand zu 1,5 Grad | [jqudr](https://app.datawrapper.de/chart/jqudr/) | ERA5, Copernicus | `erwaermung_1_5_grad.R` | `R/dw_erwaermung_1_5_grad.R` | `erwaermung_1_5_grad.yaml` | monatlich |
| Luft und Meer im Vergleich | [V7D7z](https://app.datawrapper.de/chart/V7D7z/) | ERA5, Copernicus | `luft_und_meer.R` | `R/dw_luft_und_meer.R` | `luft_und_meer.yaml` | monatlich |

Die Grafiken liegen in Datawrapper im Ordner „ClimateTracker“ (287864), in Unterordnern nach Thema: Temperatur (467771), Meereis (467772), Treibhausgase (467773), El Niño (467774); Kopien und leere Entwürfe in `_archive` (454038). Die `dw_*.R`-Skripte suchen ihre Grafik per Schlüssel nur im eigenen Unterordner. Der Ordner liegt seit 30. November 2026 in Robins privatem Bereich, nicht mehr im Team „Der Standard“. Nur OAVPA liegt außerhalb davon, weiter im Team.

## Wie ein Update abläuft

Jede Grafik hat drei Teile:

1. **Datenskript** im Hauptordner. Lädt die Quelle, prüft sie und schreibt die CSV nach `output/`. Nur Base R, damit der Workflow keine Pakete installieren muss.
2. **Stilskript** unter `R/`. Legt die Grafik einmal an und hält Farben, Achsen und Texte fest. Läuft nur lokal und von Hand.
3. **Workflow** unter `.github/workflows/`. Startet das Datenskript nach Zeitplan, committet die CSV und aktualisiert die Grafik.

Die Daten kommen auf zwei Wegen in die Grafik:

- **Über die API** (CO₂, El Niño, Meereis, Methan, 1,5 Grad, Luft und Meer): `scripts/dw_aktualisieren.sh` vergleicht die CSV mit dem, was im Chart liegt. Nur bei einem Unterschied lädt es Daten und Anmerkung hoch und veröffentlicht neu. Die monatlichen Workflows laufen deshalb täglich und tun meist nichts.
- **Als externe CSV** (Lufttemperatur, Meeresoberfläche, Jahresmittel): Die Grafik ist in Datawrapper mit der CSV auf GitHub verknüpft. Datawrapper holt die Datei [von sich aus](https://www.datawrapper.de/docs/live-updating-options): in den ersten 24 Stunden nach dem Veröffentlichen jede Minute, danach 29 Tage lang stündlich, dann nicht mehr. Leserinnen und Leser sehen neue Daten also auch ohne weiteres Zutun, solange regelmäßig veröffentlicht wird. Der Workflow pusht trotzdem zuerst, lässt Datawrapper die Datei mit `scripts/dw_externe_daten.sh` sofort holen und veröffentlicht erst dann. So stimmen auch der veröffentlichte Stand und das Vorschaubild, und ein Fehler fällt im Lauf auf statt erst in der Grafik. Die beiden Tagesgrafiken laufen alle vier Stunden und veröffentlichen nur, wenn Datawrapper die neue CSV noch nicht hat.

Was dabei gilt:

- **Eine neue Grafik veröffentlicht sich nicht von selbst.** Der Workflow hält den Entwurf aktuell. Erst wenn die Grafik einmal von Hand veröffentlicht wurde, veröffentlicht er sie bei neuen Daten wieder.
- **Titel und Untertitel fasst kein Workflow an.** Sie werden im Datawrapper-Editor geschrieben.
- **Die Anmerkung unter der Grafik gehört dem Workflow.** Sie nennt den letzten Messwert und wird bei jedem Update überschrieben. Dauerhafte Änderungen gehören ins Datenskript.
- **Veröffentlicht wird immer der ganze Entwurf.** Halbfertige Änderungen im Editor gehen beim nächsten Lauf mit live.
- **Bricht ein Datenskript ab,** weil die Quelle fehlt oder eine Prüfung anschlägt, ändert sich nichts. GitHub meldet den Fehler per Mail.

## Methodik in Kürze

**El Niño und La Niña.** Gezeigt wird der relative Niño-Index (RONI). Die NOAA bestimmt El Niño und La Niña seit 1. Februar 2026 offiziell damit ([Public Information Statement 26-05](https://www.weather.gov/media/notification/pdf_2026/pns26-05_Relative_ONI.pdf)). Der RONI zieht von der Temperaturabweichung im zentralen Pazifik die Abweichung aller Tropenmeere ab. Der ältere ONI tut das nicht und liegt wegen der Erwärmung der Meere höher: für August bis Oktober 2026 bei 2,46 statt 1,97 Grad. Wer Werte mit älteren Berichten vergleicht, muss wissen, welcher Index gemeint ist.

**Meereis.** Tageswerte der Ausdehnung aus dem Sea Ice Index, Version 4. Ausdehnung ist die Fläche aller Rasterzellen mit mindestens 15 Prozent Eis. Die CSV enthält alle Tage, auf zwei Musterjahren 2000 und 2001 hintereinander: Jede Linie ist ein Jahr und das folgende, benannt nach dem Jahr, in dem der sichtbare Ausschnitt beginnt. Im Dezember 2026 zeigt die Linie 2025 also Oktober 2025 bis Februar 2026. Sichtbar sind zwei Monate vor und nach dem letzten Messtag; `meereis.R` schreibt diesen x-Bereich nach `output/meereis/*_x_bereich.json`, `scripts/dw_aktualisieren.sh` setzt ihn mit den Daten. Eine neue Jahreslinie kommt dazu, wenn der Ausschnitt ins neue Jahr rückt, also um den 1. März; dann `R/dw_tageskurven.R` einmal laufen lassen. Bis Juli 1987 gibt es nur jeden zweiten Tag einen Wert. Tage, an denen dem Satellitenbild Daten fehlen, fallen weg, weil der Wert dann zu niedrig ist.

**Abstand zu 1,5 Grad.** Die Monatswerte sind die Abweichung vom vorindustriellen Mittel, wie sie der Copernicus-Klimadienst (C3S) in seinen Monatsberichten nennt. Das Pariser Abkommen meint mit 1,5 Grad aber die Erwärmung über viele Jahre, und ein einheitliches Maß dafür gibt es nicht. Die Grafik folgt dem [Global Temperature Trend Monitor](https://apps.climate.copernicus.eu/global-temperature-trend-monitor/) des C3S: eine Gerade durch die letzten 30 Jahre, ihr Endpunkt gilt als aktuelle Erwärmung. Wie der Monitor rechnet der Trend mit der Abweichung von 1991–2020 plus 0,88 Grad. Geprüft am Stand August 2026: Monitor 1,44 Grad und 1,5 Grad im Jänner 2029, das Skript 1,435 Grad und Jänner 2029. Der Monitor selbst hinkt hinterher (Ende November 2026 stand er noch bei August), darum die eigene Rechnung. Wann 1,5 Grad erreicht wären, nennt die Anmerkung nur auf ein Jahresdrittel genau: Kleine Änderungen an den Daten verschieben den Schnittpunkt um ein, zwei Monate.

**Luft und Meer im Vergleich.** Absolut liegen die beiden Reihen sechs Grad auseinander (rund 15 und 21 Grad), auf eine Achse passen nur die Abweichungen vom Mittel 1991–2020. Jeder Punkt ist das Mittel der zwölf Monate bis zum genannten Monat, gewichtet nach Tagen je Monat. So bewegt sich die Grafik jeden Monat, und der Dezemberwert ist das Kalenderjahr: Er trifft die Jahreswerte des C3S auf 0,0001 Grad (geprüft am 30. November 2026 für alle Jahre). Die Luftreihe gilt für die ganze Erde samt Land, die Meeresreihe für die Ozeane zwischen 60° Süd und 60° Nord und beginnt erst 1979.

**Methan.** Weltweites Monatsmittel aus dem Messnetz der NOAA, anders als die CO₂-Kurve, die eine einzelne Station zeigt. Die Werte erscheinen mit etwa drei Monaten Verzug, die jüngsten sind vorläufig.

**CO₂.** Monatsmittel am Mauna Loa. Besonderheiten der Reihe stehen im Kopf von `co2_keeling.R`.

**Tagesgrafiken.** Luft, Meer und Meereis zeigen jedes Jahr als eigene Linie über ein Musterjahr: das laufende Jahr in Rost, die beiden davor in Schiefer und Blaugrau, alle früheren als helle Wolke. Luft und Meer gibt es je als Temperatur und als Abweichung vom Mittel 1991–2020, Buttons über dem Untertitel wechseln zwischen den beiden. Den Stil setzt `R/dw_tageskurven.R`, zu Neujahr einmal laufen lassen. Die jüngsten ERA5-Werte sind vorläufig. Die Anmerkung nennt den Tag, an dem zuletzt neue Daten kamen, die Daten selbst enden zwei bis drei Tage früher.

## Eine neue Grafik bauen

1. Datenskript schreiben wie `el_nino.R`: Quelle im Kopf, Prüfungen mit `stopifnot()`, am Ende `datawrapper_data.csv` und `datawrapper_note.txt` in einem eigenen Ordner unter `output/`. Die Anmerkung darf nur von den Daten abhängen, nicht vom Tag des Laufs.
2. Stilskript unter `R/` schreiben wie `R/dw_el_nino.R` und laufen lassen. Es legt die Grafik unveröffentlicht mit einem Platzhalter als Titel an.
3. Im Stilskript das Datum im Tooltip festlegen (`tooltip-x-format`). Ohne eigenes Format zeigt der Tooltip nur, was an der Achse steht, also oft bloß Monat oder Jahr. Tageswerte bekommen `"D. MMMM YYYY"`, Monatswerte `"MMMM YYYY"`. Bei Grafiken, die jedes Jahr als eigene Linie über ein Musterjahr legen, entfällt das Jahr: `"D. MMMM"`.
4. `el_nino.yaml` kopieren, Namen, Skript, Ordner und Chart-ID anpassen. Eine krumme Minute im Zeitplan wählen: Zur vollen Stunde stauen sich die Läufe bei GitHub.
5. Titel im Editor tippen und veröffentlichen. Ab dann übernimmt der Workflow.

## Einrichtung

- GitHub, Secret `DW_KEY`: API-Key für Datawrapper.
- GitHub, Variable `DW_CHART_ID_CO2`: Chart-ID der CO₂-Grafik. Die übrigen IDs stehen in den Workflows.
- Lokal für die Stilskripte: das R-Paket `dw` und die Farbpalette, Pfade stehen in den Skripten.
- `R/dw_status.R` listet, was im Ordner offen ist: Titel fehlt, nicht veröffentlicht, kein Skript.

## Bekannte Lücken

- Die Grafik zur Abweichung der Meerestemperatur (früher Us8SE) gibt es nicht mehr. `daily_sst.R` schreibt `daily_sst_anomalies.csv` weiter, falls sie wiederkommt.
- GitHub startet geplante Läufe oft Stunden nach der eingestellten Zeit, Anfang Dezember 2026 bis zu 22 Stunden. Lufttemperatur und Meeresoberfläche laufen deshalb alle vier Stunden: Solange GitHub jeden Lauf nachholt, liegt die Grafik so höchstens gut vier Stunden hinter der Quelle, egal wie spät die Läufe starten. Die übrigen Workflows laufen einmal täglich. Von Hand geht es sofort: `gh workflow run daily_global_anomalies.yaml`.
- Die Weltkarte der Meerestemperatur ([koKmH](https://app.datawrapper.de/chart/koKmH/)) entsteht nur lokal und ist nicht automatisiert.
