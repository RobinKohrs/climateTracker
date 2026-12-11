# Grafik: El Niño und La Niña (relativer Niño-Index der NOAA)
# Chart:  https://app.datawrapper.de/chart/Dk5pT/
# Ordner: 467774 (ClimateTracker/El Niño)
#
# Legt die Grafik an und setzt Stil und Texte. Die laufenden Daten-Updates
# macht danach .github/workflows/el_nino.yaml.
#
# Voraussetzung: el_nino.R ist gelaufen (output/el_nino/...).
# Starten mit: LC_ALL=en_US.UTF-8 Rscript R/dw_el_nino.R

devtools::load_all("/Users/rk/projects/personal/r/dw")
source("~/projects/colors/exports/palette.R")

api_key <- dw_key_dst()
dw_dir <- 467774
key <- "el_nino_roni"

# Theme und Sprache von der Meerestemperatur-Grafik im selben Ordner
vorlage <- dw_get_chart("EsGwu", api_key)


# Daten ----------------------------------------------------------------------

roni_dw <- read.csv("output/el_nino/datawrapper_data.csv")
note <- paste(readLines("output/el_nino/datawrapper_note.txt", encoding = "UTF-8"), collapse = " ")


# Farben ---------------------------------------------------------------------

ressort <- ressorts$wissenschaft
farbe_el_nino <- ressort$highlight
farbe_la_nina <- ressort$zweite
farbe_linie <- ressort$schrift
farbe_schwelle <- ressort$kontext_linie


# Texte ----------------------------------------------------------------------

# Platzhalter, der echte Titel kommt im Editor
titel <- "el niño / la niña index"

intro <- paste0(
  "Temperaturabweichung im zentralen Pazifik am Äquator, bereinigt um die ",
  "Erwärmung der Tropenmeere, Dreimonatsmittel in Grad Celsius"
)

# Weißer Umriss, damit die Wörter auch über der Fläche lesbar bleiben
umriss_css <- paste(
  sprintf("%dpx %dpx 1px #ffffff", c(-1, 0, 1, -1, 1, -1, 0, 1), c(-1, -1, -1, 0, 0, 1, 1, 1)),
  collapse = ","
)

flaechenfarbe <- function(text, farbe) {
  paste0('<span style="color:', farbe, ';font-weight:700;text-shadow:', umriss_css, '">', text, "</span>")
}

beschriftung <- function(text, x, y, ausrichtung, mobil = TRUE) {
  list(
    x = x, y = y, dx = 0, dy = 0,
    text = text,
    align = ausrichtung,
    size = 15,
    bg = FALSE, bold = FALSE, italic = FALSE, underline = FALSE,
    showMobile = mobil, showDesktop = TRUE, mobileFallback = FALSE
  )
}

schwelle <- function(wert) {
  list(
    type = "y",
    display = "line",
    color = farbe_schwelle,
    opacity = 100L,
    position = list(y0 = wert, y1 = wert),
    strokeType = "dashed",
    strokeWidth = 1L
  )
}


# Metadaten ------------------------------------------------------------------

metadata <- list(
  describe = list(
    intro = intro,
    byline = "",
    `source-name` = "NOAA Climate Prediction Center",
    `source-url` = "https://www.cpc.ncep.noaa.gov/products/analysis_monitoring/enso/roni/"
  ),
  annotate = list(notes = note),
  data = list(
    `column-format` = list(
      Index = list(type = "auto", `number-prepend` = "", `number-append` = " °C")
    )
  ),
  publish = list(blocks = list(`get-the-data` = FALSE)),
  visualize = list(
    lines = list(
      Index = list(
        title = "Niño-Index",
        width = "style3",
        colorKey = FALSE,
        directLabel = FALSE,
        symbols = list(enabled = TRUE, on = "last", size = 4),
        valueLabels = list(first = FALSE, enabled = TRUE)
      )
    ),
    `color-category` = list(map = list(Index = farbe_linie)),
    # Eine Fläche, zwei Farben: über null El Niño, unter null La Niña
    `custom-area-fills` = list(
      list(
        from = "Index",
        to = "--zero-baseline--",
        # Verdreht, aber so rechnet Datawrapper: colorNegative gilt, wo die
        # Linie über dem Ziel der Füllung liegt
        color = farbe_la_nina,
        colorNegative = farbe_el_nino,
        useMixedColors = TRUE,
        opacity = 0.85,
        interpolation = "linear"
      )
    ),
    # Fest und symmetrisch: Nulllinie in der Mitte, oben und unten Platz
    # für die Beschriftung
    `custom-range-y` = list("-3", "3"),
    `y-grid` = "on",
    `y-grid-format` = "+0",
    `y-grid-subdivide` = FALSE,
    `custom-ticks-y` = "-2,-1,0,1,2",
    `y-grid-labels` = "inside",
    `y-grid-label-align` = "left",
    `tooltip-number-format` = "+0.00",
    # Ohne eigenes Format zeigt der Tooltip nur das Jahr. Der Monat ist
    # der mittlere des Dreimonatsmittels.
    `tooltip-x-format` = "MMMM YYYY",
    `value-labels-format` = "+0.0",
    plotHeightMode = "fixed",
    plotHeightFixed = 300L,
    `range-annotations` = list(schwelle(0.5), schwelle(-0.5)),
    `text-annotations` = list(
      beschriftung(paste(flaechenfarbe("El Niño", farbe_el_nino), "ab +0,5 °C"), "1951-06-15", 2.95, "tl"),
      beschriftung(paste(flaechenfarbe("La Niña", farbe_la_nina), "ab −0,5 °C"), "1951-06-15", -2.95, "bl")
    )
  )
)


# Anlegen oder aktualisieren -------------------------------------------------

# Gibt es das Chart schon, bleiben Titel und Untertitel, wie sie im Editor stehen
gibt_es_schon <- !is.null(dw_folder_key_index(dw_dir, api_key)[[key]])
if (gibt_es_schon) {
  titel <- NULL
  metadata$describe$intro <- NULL
}

chart_id <- dw_create_or_update(
  key = key,
  dw_dir = dw_dir,
  title = titel,
  type = "d3-lines",
  data = roni_dw,
  metadata = metadata,
  theme = vorlage$theme,
  # veröffentlicht wird im Editor, sobald der Titel steht
  publish = FALSE,
  api_key = api_key,
  script = "R/dw_el_nino.R"
)

# Sprache gilt nicht über metadata, sondern als eigenes Feld am Chart
if (!dw_dry_run()) {
  dw_edit_chart(chart_id, list(language = vorlage$language), api_key)
}

message("Chart-ID für .github/workflows/el_nino.yaml: ", chart_id)
