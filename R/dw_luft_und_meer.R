# Grafik: Erwärmung von Luft und Meeresoberfläche im Vergleich
# Chart:  https://app.datawrapper.de/chart/V7D7z/
# Ordner: 467771 (ClimateTracker/Temperatur)
#
# Legt die Grafik an und setzt Stil und Texte. Die laufenden Daten-Updates
# macht danach .github/workflows/luft_und_meer.yaml.
#
# Voraussetzung: luft_und_meer.R ist gelaufen (output/luft_und_meer/...).
# Starten mit: LC_ALL=en_US.UTF-8 Rscript R/dw_luft_und_meer.R

devtools::load_all("/Users/rk/projects/personal/r/dw")
source("~/projects/colors/exports/palette.R")

api_key <- dw_key_dst()
dw_dir <- 467771
key <- "luft_und_meer"

# Theme und Sprache von der Meerestemperatur-Grafik im selben Ordner
vorlage <- dw_get_chart("EsGwu", api_key)


# Daten ----------------------------------------------------------------------

luft_meer_dw <- read.csv("output/luft_und_meer/datawrapper_data.csv")
note <- paste(readLines("output/luft_und_meer/datawrapper_note.txt", encoding = "UTF-8"), collapse = " ")


# Farben ---------------------------------------------------------------------

ressort <- ressorts$wissenschaft
farbe_luft <- ressort$highlight
# Blau fürs Meer, dieselbe Farbe wie La Niña in der El-Niño-Grafik
farbe_meer <- ressort$zweite
farbe_null <- ressort$schrift


# Texte ----------------------------------------------------------------------

# Platzhalter, der echte Titel kommt im Editor
titel <- "luft und meer, titel tbd"

intro <- paste0(
  "Temperatur von Luft und Meeresoberfläche, Abweichung vom Mittel der ",
  "Jahre 1991 bis 2020 in Grad Celsius, über zwölf Monate gemittelt"
)

spalte_mit_einheit <- list(type = "auto", `number-prepend` = "", `number-append` = " °C")

linie <- function(name) {
  list(
    title = name,
    width = "style1",
    colorKey = TRUE,
    directLabel = FALSE,
    symbols = list(enabled = TRUE, on = "last", size = 4),
    valueLabels = list(first = FALSE, enabled = TRUE)
  )
}


# Metadaten ------------------------------------------------------------------

metadata <- list(
  describe = list(
    intro = intro,
    byline = "",
    `source-name` = "Copernicus Climate Change Service, ERA5",
    `source-url` = "https://pulse.climate.copernicus.eu/"
  ),
  annotate = list(notes = note),
  data = list(
    `column-format` = list(
      Luft = spalte_mit_einheit,
      Meer = spalte_mit_einheit
    )
  ),
  publish = list(blocks = list(`get-the-data` = FALSE)),
  visualize = list(
    # Spaltennamen der CSV sind die Schlüssel
    lines = list(
      Luft = linie("Luft"),
      Meer = linie("Meeresoberfläche")
    ),
    `color-category` = list(map = list(
      Luft = farbe_luft,
      Meer = farbe_meer
    )),
    `value-label-colors` = TRUE,
    `y-grid` = "on",
    `y-grid-format` = "+0.0",
    `y-grid-subdivide` = FALSE,
    `custom-ticks-y` = "-0.5,0,0.5",
    `y-grid-labels` = "inside",
    `y-grid-label-align` = "left",
    `tooltip-number-format` = "+0.00",
    `value-labels-format` = "+0.00",
    # Monatswerte: Ohne eigenes Format zeigt der Tooltip nur das Jahr
    `tooltip-x-format` = "MMMM YYYY",
    plotHeightMode = "fixed",
    plotHeightFixed = 320L,
    # Nulllinie ist das Mittel 1991 bis 2020. Ohne Beschriftung: Um die Null
    # herum ist kein Platz, der Untertitel nennt das Mittel.
    `range-annotations` = list(
      list(
        type = "y",
        display = "line",
        color = farbe_null,
        opacity = 100L,
        position = list(y0 = 0, y1 = 0),
        strokeType = "solid",
        strokeWidth = 1L
      )
    ),
    `text-annotations` = list()
  )
)


# Anlegen oder aktualisieren -------------------------------------------------

# Gibt es das Chart schon, bleiben Titel und Untertitel, wie sie im Editor stehen
gibt_es_schon <- !is.null(dw_folder_key_index(dw_dir, api_key)[[key]])
if (gibt_es_schon) {
  titel <- NULL
  metadata$describe$intro <- NULL
} else {
  # Starthöhe, bis der Editor beim ersten Öffnen selbst misst
  metadata$publish$`embed-height` <- 560L
}

chart_id <- dw_create_or_update(
  key = key,
  dw_dir = dw_dir,
  title = titel,
  type = "d3-lines",
  data = luft_meer_dw,
  metadata = metadata,
  theme = vorlage$theme,
  # veröffentlicht wird im Editor, sobald der Titel steht
  publish = FALSE,
  api_key = api_key,
  script = "R/dw_luft_und_meer.R"
)

# Sprache gilt nicht über metadata, sondern als eigenes Feld am Chart
if (!dw_dry_run()) {
  dw_edit_chart(chart_id, list(language = vorlage$language), api_key)
}

message("Chart-ID für .github/workflows/luft_und_meer.yaml: ", chart_id)
