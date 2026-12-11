# Grafik: Methan in der Luft, weltweites Monatsmittel
# Chart:  https://app.datawrapper.de/chart/wulBt/
# Ordner: 467773 (ClimateTracker/Treibhausgase)
#
# Legt die Grafik an und setzt Stil und Texte. Die laufenden Daten-Updates
# macht danach .github/workflows/methan.yaml.
#
# Voraussetzung: methan.R ist gelaufen (output/methan/...).
# Starten mit: LC_ALL=en_US.UTF-8 Rscript R/dw_methan.R

devtools::load_all("/Users/rk/projects/personal/r/dw")
source("~/projects/colors/exports/palette.R")

api_key <- dw_key_dst()
dw_dir <- 467773
key <- "methan_global"

# Theme und Sprache von der Meerestemperatur-Grafik im selben Ordner
vorlage <- dw_get_chart("EsGwu", api_key)


# Daten ----------------------------------------------------------------------

ch4_dw <- read.csv("output/methan/datawrapper_data.csv")
note <- paste(readLines("output/methan/datawrapper_note.txt", encoding = "UTF-8"), collapse = " ")


# Farben ---------------------------------------------------------------------

ressort <- ressorts$wissenschaft
farbe_methan <- ressort$highlight
farbe_pause <- ressort$kontext


# Texte ----------------------------------------------------------------------

# Platzhalter, der echte Titel kommt im Editor
titel <- "Methan, Titel kommt noch"

intro <- paste0(
  "Methan-Konzentration der Luft im weltweiten Monatsmittel, ",
  "in Teilchen pro Milliarde (ppb)"
)


# Metadaten ------------------------------------------------------------------

metadata <- list(
  describe = list(
    intro = intro,
    byline = "",
    `source-name` = "NOAA Global Monitoring Laboratory",
    `source-url` = "https://gml.noaa.gov/ccgg/trends_ch4/"
  ),
  annotate = list(notes = note),
  data = list(
    `column-format` = list(
      Methan = list(type = "auto", `number-prepend` = "", `number-append` = " ppb")
    )
  ),
  publish = list(blocks = list(`get-the-data` = FALSE)),
  visualize = list(
    lines = list(
      Methan = list(
        title = "Methan",
        width = "style1",
        colorKey = FALSE,
        directLabel = FALSE,
        symbols = list(enabled = TRUE, on = "last", size = 4),
        valueLabels = list(first = FALSE, enabled = TRUE)
      )
    ),
    `color-category` = list(map = list(Methan = farbe_methan)),
    `y-grid` = "on",
    `y-grid-format` = "0,0",
    `y-grid-labels` = "inside",
    `y-grid-label-align` = "left",
    `tooltip-number-format` = "0,0",
    # Monatswerte: Ohne eigenes Format zeigt der Tooltip nur das Jahr
    `tooltip-x-format` = "MMMM YYYY",
    `value-labels-format` = "0,0",
    plotHeightMode = "fixed",
    plotHeightFixed = 300L,
    # Geprüft an den Jahresmitteln: 2000 1773 ppb, 2006 1775 ppb
    `range-annotations` = list(
      list(
        type = "x",
        display = "range",
        color = farbe_pause,
        opacity = 70L,
        position = list(x0 = "2000-01-01", x1 = "2006-12-31"),
        strokeType = "solid",
        strokeWidth = 1L
      )
    ),
    `text-annotations` = list(
      list(
        x = "2007-06-15", y = 1700, dx = 0, dy = 0,
        text = "Von 2000 bis 2006<br>stieg der Wert kaum",
        align = "tl",
        size = 15,
        bg = FALSE, bold = FALSE, italic = FALSE, underline = FALSE,
        showMobile = TRUE, showDesktop = TRUE, mobileFallback = FALSE
      )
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
  data = ch4_dw,
  metadata = metadata,
  theme = vorlage$theme,
  # veröffentlicht wird im Editor, sobald der Titel steht
  publish = FALSE,
  api_key = api_key,
  script = "R/dw_methan.R"
)

# Sprache gilt nicht über metadata, sondern als eigenes Feld am Chart
if (!dw_dry_run()) {
  dw_edit_chart(chart_id, list(language = vorlage$language), api_key)
}

message("Chart-ID für .github/workflows/methan.yaml: ", chart_id)
