# Grafiken: gemeinsamer Stil der Tagesgrafiken, ein Jahr pro Linie
# Charts:  https://app.datawrapper.de/chart/4yT7h/ (Lufttemperatur)
#          https://app.datawrapper.de/chart/yOtYK/ (Lufttemperatur, Abweichung)
#          https://app.datawrapper.de/chart/EsGwu/ (Meeresoberfläche)
#          https://app.datawrapper.de/chart/CFvbL/ (Meeresoberfläche, Abweichung)
#          https://app.datawrapper.de/chart/ilzgs/ (Meereis Arktis)
#          https://app.datawrapper.de/chart/JBqMd/ (Meereis Antarktis)
# Ordner:  467771 (ClimateTracker/Temperatur), 467772 (ClimateTracker/Meereis)
#
# Setzt Farben, Linien, Achsen, Quelle und die Buttons zwischen Temperatur und
# Abweichung. Titel und Untertitel bleiben, wie sie im Editor stehen.
# Zu Neujahr kommt in jeder CSV ein Jahr dazu: git pull, dann einmal laufen lassen.
#
# Probelauf:   DW_DRY_RUN=1 LC_ALL=en_US.UTF-8 Rscript R/dw_tageskurven.R
# Starten mit: LC_ALL=en_US.UTF-8 Rscript R/dw_tageskurven.R

devtools::load_all("/Users/rk/projects/personal/r/dw")
source("~/projects/colors/exports/palette.R")

api_key <- dw_key_dst()

luft <- c(Temperatur = "4yT7h", Abweichung = "yOtYK")
meer <- c(Temperatur = "EsGwu", Abweichung = "CFvbL")

temperatur <- list(einheit = " °C", achse = "0.0", zahl = "0.00", nulllinie = FALSE, ab_null = FALSE)
abweichung <- list(einheit = " °C", achse = "+0.0", zahl = "+0.00", nulllinie = TRUE, ab_null = FALSE)
eis <- list(einheit = " Mio. km²", achse = "0", zahl = "0.00", nulllinie = FALSE, ab_null = TRUE)

grafiken <- list(
  # aus daily_global_anomalies.R
  `4yT7h` = c(temperatur, csv = "output/daily_global_anomaly/daily_global_temperature.csv", paar = list(luft)),
  yOtYK = c(abweichung, csv = "output/daily_global_anomaly/daily_global_anomalies.csv", paar = list(luft)),
  # aus daily_sst.R
  EsGwu = c(temperatur, csv = "output/daily_sst/daily_sst.csv", paar = list(meer)),
  CFvbL = c(abweichung, csv = "output/daily_sst/daily_sst_anomalies.csv", paar = list(meer)),
  # aus meereis.R
  ilzgs = c(eis, csv = "output/meereis/arktis_datawrapper.csv", paar = list(NULL)),
  JBqMd = c(eis, csv = "output/meereis/antarktis_datawrapper.csv", paar = list(NULL))
)


# Farben ---------------------------------------------------------------------

ressort <- ressorts$wissenschaft
# laufendes Jahr, Vorjahr, das Jahr davor
farbe_jahre <- c(ressort$highlight, farben[["schiefer"]], farben[["blaugrau"]])
# Fast weiß, halb durchsichtig: Viele Jahre übereinander ergeben eine Wolke
farbe_frueher <- paste0(ressort$kontext, "59")


# Bausteine ------------------------------------------------------------------

# Datawrapper führt Einstellungen je Linie zusammen, darum jeder Schlüssel für jede Linie
linie <- function(name, breite, legende, punkt) {
  list(
    title = name,
    width = breite,
    colorKey = legende,
    directLabel = FALSE,
    bgStroke = legende,
    # sonst reißt jede Linie am 29. Februar ab
    connectMissingPoints = TRUE,
    symbols = list(enabled = punkt, on = "last", size = 4L, style = "fill"),
    valueLabels = list(enabled = punkt, first = FALSE, last = TRUE)
  )
}

knopf_stil <- "display:inline-block;margin-right:4px;padding:2px 9px;border-radius:3px;font-size:0.9em;text-decoration:none"
leiste_anfang <- '<span style="display:block;margin-bottom:10px">'

# Aktive Grafik dunkel und ohne Link, die andere hell und verlinkt
umschalter <- function(paar, aktiv) {
  knoepfe <- vapply(names(paar), function(name) {
    if (paar[[name]] == aktiv) {
      sprintf('<b style="%s;font-weight:400;background:%s;color:#ffffff">%s</b>', knopf_stil, ressort$schrift, name)
    } else {
      sprintf(
        '<a href="https://datawrapper.dwcdn.net/%s/" target="_self" style="%s;background:%s;color:%s">%s</a>',
        paar[[name]], knopf_stil, ressort$kontext, ressort$schrift, name
      )
    }
  }, character(1))
  paste0(leiste_anfang, paste(knoepfe, collapse = ""), "</span>")
}

# Null ist das Mittel 1991 bis 2020
# Schlüssel so geordnet wie in Datawrapper, sonst meldet jeder Lauf eine Änderung
nulllinie <- list(list(
  type = "y",
  color = ressort$schrift,
  display = "line",
  opacity = 100L,
  position = list(y0 = 0L, y1 = 0L),
  strokeType = "solid",
  strokeWidth = 1L
))
nulltext <- list(list(
  bg = TRUE,
  dx = 0L,
  dy = -2L,
  bold = FALSE,
  size = 15L,
  text = "Mittel 1991–2020",
  align = "bl",
  color = ressort$schrift,
  width = 45L,
  italic = FALSE,
  position = list(x = "2000/07/01", y = 0L),
  underline = FALSE,
  showMobile = TRUE,
  showDesktop = TRUE,
  connectorLine = list(enabled = FALSE),
  mobileFallback = FALSE
))


# Setzen ---------------------------------------------------------------------

for (chart_id in names(grafiken)) {
  g <- grafiken[[chart_id]]

  werte <- read.csv(g$csv, check.names = FALSE)
  jahre <- grep("^[0-9]{4}$", names(werte), value = TRUE)
  aktuell <- max(jahre)
  bunt <- as.character(as.integer(aktuell) - 0:2)

  linien <- lapply(jahre, function(j) linie(j, "style3", FALSE, FALSE))
  names(linien) <- jahre
  linienfarben <- as.list(rep(farbe_frueher, length(jahre)))
  names(linienfarben) <- jahre
  for (i in 1:3) {
    linien[[bunt[i]]] <- linie(bunt[i], if (i == 1) "style1" else "style0", TRUE, i == 1)
    linienfarben[[bunt[i]]] <- farbe_jahre[i]
  }

  spalte <- list(type = "auto", `number-prepend` = "", `number-append` = g$einheit)
  formate <- rep(list(spalte), length(jahre))
  names(formate) <- jahre

  chart <- dw_fetch_chart(chart_id, api_key)
  # Einträge, die keine Jahre sind (leerer Index der CSV, alte Linien), bleiben, wie sie sind
  vorher <- chart$properties$metadata
  formate <- modifyList(vorher$data$`column-format`, formate)
  linien <- modifyList(vorher$visualize$lines, linien)
  linienfarben <- modifyList(vorher$visualize$`color-category`$map, linienfarben)
  chart <- dw_set_prop(
    chart,
    "metadata.custom.script" = "R/dw_tageskurven.R",
    "metadata.data.column-format" = formate,
    "metadata.visualize.lines" = linien,
    "metadata.visualize.color-category" = list(map = linienfarben),
    "metadata.visualize.custom-area-fills" = list(),
    "metadata.visualize.x-grid" = "off",
    "metadata.visualize.x-grid-format" = "MMM",
    "metadata.visualize.tooltip-x-format" = "D. MMMM",
    "metadata.visualize.y-grid" = "on",
    "metadata.visualize.y-grid-format" = g$achse,
    "metadata.visualize.y-grid-subdivide" = TRUE,
    "metadata.visualize.y-grid-labels" = "inside",
    "metadata.visualize.y-grid-label-align" = "left",
    # Ausdehnung ist eine Fläche, die Achse beginnt bei null
    "metadata.visualize.custom-range-y" = if (g$ab_null) list("0", "") else list("", ""),
    "metadata.visualize.tooltip-number-format" = g$zahl,
    "metadata.visualize.value-labels-format" = g$zahl,
    "metadata.visualize.value-label-colors" = TRUE,
    "metadata.visualize.plotHeightMode" = "fixed",
    "metadata.visualize.plotHeightFixed" = 300L,
    "metadata.visualize.range-annotations" = if (g$nulllinie) nulllinie else list(),
    "metadata.visualize.text-annotations" = if (g$nulllinie) nulltext else list()
  )

  if (chart_id %in% c(luft, meer)) {
    chart <- dw_set_prop(
      chart,
      "metadata.describe.source-name" = "Copernicus Climate Change Service, ERA5",
      "metadata.describe.source-url" = "https://pulse.climate.copernicus.eu/"
    )
  }

  # Buttons vor den Untertitel, eine alte Leiste fliegt vorher raus.
  # Nur wenn beide Grafiken veröffentlicht sind, sonst führt ein Link ins Leere
  if (!is.null(g$paar)) {
    untertitel <- chart$properties$metadata$describe$intro
    untertitel <- sub(paste0("^", leiste_anfang, ".*?</span>"), "", untertitel, perl = TRUE)
    beide_live <- all(vapply(g$paar, function(id) !is.null(dw_get_chart(id, api_key)$publishedAt), logical(1)))
    leiste <- if (beide_live) umschalter(g$paar, chart_id) else ""
    chart <- dw_set_prop(chart, "metadata.describe.intro" = paste0(leiste, untertitel))
  }

  aenderung <- dw_diff_lists(chart$properties, chart$original_properties)
  if (length(aenderung) == 0) next

  # dw_push_updates() kennt DW_DRY_RUN nicht
  if (dw_dry_run()) {
    message(chart_id, " würde sich ändern (farbig ", paste(bunt, collapse = ", "), "):")
    str(aenderung, max.level = 4, list.len = 8)
  } else {
    dw_push_updates(chart, confirm = FALSE)
  }
}
