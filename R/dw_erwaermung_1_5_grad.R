# Grafik: Wie nah die Welt an 1,5 Grad ist (Monatswerte und 30-Jahres-Trend)
# Chart:  https://app.datawrapper.de/chart/jqudr/
# Ordner: 287864
#
# Legt die Grafik an und setzt Stil und Texte. Die laufenden Daten-Updates
# macht danach .github/workflows/erwaermung_1_5_grad.yaml.
#
# Voraussetzung: erwaermung_1_5_grad.R ist gelaufen (output/erwaermung/...).
# Starten mit: LC_ALL=en_US.UTF-8 Rscript R/dw_erwaermung_1_5_grad.R

devtools::load_all("/Users/rk/projects/personal/r/dw")
source("~/projects/colors/exports/palette.R")

api_key <- dw_key_dst()
dw_dir <- 287864
key <- "erwaermung_1_5_grad"

# Theme und Sprache von der Meerestemperatur-Grafik im selben Ordner
vorlage <- dw_get_chart("EsGwu", api_key)


# Daten ----------------------------------------------------------------------

erwaermung_dw <- read.csv("output/erwaermung/datawrapper_data.csv")
note <- paste(readLines("output/erwaermung/datawrapper_note.txt", encoding = "UTF-8"), collapse = " ")


# Farben ---------------------------------------------------------------------

ressort <- ressorts$wissenschaft
farbe_trend <- ressort$highlight
farbe_monate <- ressort$kontext_linie
farbe_grenze <- ressort$schrift


# Texte ----------------------------------------------------------------------

# Platzhalter, den Titel tippt Robin im Editor
titel <- "wie nah an 1,5 grad"

intro <- paste0(
  "Abweichung der globalen Lufttemperatur vom vorindustriellen Mittel ",
  "der Jahre 1850 bis 1900, in Grad Celsius"
)

spalte_mit_einheit <- list(type = "auto", `number-prepend` = "", `number-append` = " °C")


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
      Monatswert = spalte_mit_einheit,
      Trend = spalte_mit_einheit
    )
  ),
  publish = list(blocks = list(`get-the-data` = FALSE)),
  visualize = list(
    # Spaltennamen der CSV sind die Schlüssel
    lines = list(
      Monatswert = list(
        title = "einzelne Monate",
        width = "style3",
        colorKey = TRUE,
        directLabel = FALSE
      ),
      Trend = list(
        title = "Trend der vergangenen 30 Jahre",
        width = "style1",
        colorKey = TRUE,
        directLabel = FALSE,
        symbols = list(enabled = TRUE, on = "last", size = 4),
        valueLabels = list(first = FALSE, enabled = TRUE)
      )
    ),
    `color-category` = list(map = list(
      Monatswert = farbe_monate,
      Trend = farbe_trend
    )),
    `y-grid` = "on",
    `y-grid-format` = "0.0",
    `y-grid-subdivide` = FALSE,
    `custom-ticks-y` = "0,0.5,1,1.5",
    `y-grid-labels` = "inside",
    `y-grid-label-align` = "left",
    `tooltip-number-format` = "0.00",
    `value-labels-format` = "0.00",
    # Monatswerte: Ohne eigenes Format zeigt der Tooltip nur das Jahr
    `tooltip-x-format` = "MMMM YYYY",
    plotHeightMode = "fixed",
    plotHeightFixed = 320L,
    `range-annotations` = list(
      list(
        type = "y",
        display = "line",
        color = farbe_grenze,
        opacity = 100L,
        position = list(y0 = 1.5, y1 = 1.5),
        strokeType = "solid",
        strokeWidth = 1L
      )
    ),
    `text-annotations` = list(
      list(
        x = "1971-01-01", y = 1.5, dx = 0, dy = -4,
        text = "1,5-Grad-Grenze",
        align = "bl",
        size = 15,
        bg = FALSE, bold = FALSE, italic = FALSE, underline = FALSE,
        showMobile = TRUE, showDesktop = TRUE, mobileFallback = FALSE
      )
    )
  )
)


# Anlegen oder aktualisieren -------------------------------------------------

# Nach dem ersten Lauf gehören Titel und Untertitel Robin
gibt_es_schon <- !is.null(dw_folder_key_index(dw_dir, api_key)[[key]])
if (gibt_es_schon) {
  titel <- NULL
  metadata$describe$intro <- NULL
} else {
  # Starthöhe, bis der Editor beim ersten Öffnen selbst misst
  metadata$publish$`embed-height` <- 540L
}

chart_id <- dw_create_or_update(
  key = key,
  dw_dir = dw_dir,
  title = titel,
  type = "d3-lines",
  data = erwaermung_dw,
  metadata = metadata,
  theme = vorlage$theme,
  # Robin veröffentlicht selbst, sobald der Titel steht
  publish = FALSE,
  api_key = api_key,
  script = "R/dw_erwaermung_1_5_grad.R"
)

# Sprache gilt nicht über metadata, sondern als eigenes Feld am Chart
if (!dw_dry_run()) {
  dw_edit_chart(chart_id, list(language = vorlage$language), api_key)
}

message("Chart-ID für .github/workflows/erwaermung_1_5_grad.yaml: ", chart_id)
