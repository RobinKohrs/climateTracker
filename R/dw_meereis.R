# Grafik: Meereis in Arktis und Antarktis, je eine Grafik
# Charts: https://app.datawrapper.de/chart/ilzgs/ (Arktis)
#         https://app.datawrapper.de/chart/JBqMd/ (Antarktis)
# Ordner: 287864
#
# Legt beide Grafiken an und setzt Stil und Texte. Die laufenden Daten-Updates
# macht danach .github/workflows/meereis.yaml.
#
# Voraussetzung: meereis.R ist gelaufen (output/meereis/...).
# Starten mit: LC_ALL=en_US.UTF-8 Rscript R/dw_meereis.R

devtools::load_all("/Users/rk/projects/personal/r/dw")
source("~/projects/colors/exports/palette.R")

api_key <- dw_key_dst()
dw_dir <- 287864

# Theme und Sprache von der Meerestemperatur-Grafik im selben Ordner
vorlage <- dw_get_chart("EsGwu", api_key)


# Farben ---------------------------------------------------------------------

ressort <- ressorts$wissenschaft
farbe_eis <- ressort$highlight
farbe_mittel <- ressort$kontext_linie
# Fast weiß auf dem hellblauen Grund: Das Band liest sich als Eis
farbe_band <- ressort$kontext


# Texte ----------------------------------------------------------------------

# Platzhalter, die Titel tippt Robin im Editor
regionen <- list(
  arktis = list(
    key = "meereis_arktis",
    titel = "Titel folgt…",
    wo = "in der Arktis"
  ),
  antarktis = list(
    key = "meereis_antarktis",
    titel = "meereis antarktis",
    wo = "rund um die Antarktis"
  )
)

# Das Band ist keine Serie, darum ein eigenes Farbfeld im Untertitel
farbfeld <- paste0(
  '<span style="display:inline-block;width:12px;height:12px;border-radius:2px;',
  "margin-right:6px;vertical-align:-1px;background:", farbe_band, '"></span>'
)

intro_text <- function(wo) {
  paste0(
    "Tägliche Ausdehnung des Meereises ", wo, " in Millionen Quadratkilometern",
    "<br>", farbfeld, "üblicher Bereich in den Jahren 1981 bis 2010"
  )
}

spalte_mit_einheit <- list(type = "auto", `number-prepend` = "", `number-append` = " Mio. km²")

unsichtbar <- function(name) {
  list(title = name, width = "invisible", colorKey = FALSE, directLabel = FALSE)
}


# Anlegen oder aktualisieren -------------------------------------------------

for (region in names(regionen)) {
  einstellung <- regionen[[region]]

  eis_dw <- read.csv(sprintf("output/meereis/%s_datawrapper.csv", region))
  note <- paste(
    readLines(sprintf("output/meereis/%s_note.txt", region), encoding = "UTF-8"),
    collapse = " "
  )

  metadata <- list(
    describe = list(
      intro = intro_text(einstellung$wo),
      byline = "",
      `source-name` = "National Snow and Ice Data Center",
      `source-url` = "https://nsidc.org/data/g02135/versions/4"
    ),
    annotate = list(notes = note),
    data = list(
      `column-format` = list(
        Ausdehnung = spalte_mit_einheit,
        Mittel = spalte_mit_einheit,
        Unten = spalte_mit_einheit,
        Oben = spalte_mit_einheit
      )
    ),
    publish = list(blocks = list(`get-the-data` = FALSE)),
    visualize = list(
      # Spaltennamen der CSV sind die Schlüssel
      lines = list(
        Ausdehnung = list(
          title = "Ausdehnung",
          width = "style1",
          colorKey = TRUE,
          directLabel = FALSE,
          symbols = list(enabled = TRUE, on = "last", size = 4),
          valueLabels = list(first = FALSE, enabled = TRUE)
        ),
        Mittel = list(
          title = "Mittel 1981 bis 2010",
          width = "style3",
          dash = "style1",
          colorKey = TRUE,
          directLabel = FALSE
        ),
        # Ränder des Bands, die Namen stehen nur im Tooltip
        Unten = unsichtbar("üblicher Bereich, unterer Rand"),
        Oben = unsichtbar("üblicher Bereich, oberer Rand")
      ),
      `color-category` = list(map = list(
        Ausdehnung = farbe_eis,
        Mittel = farbe_mittel,
        Unten = farbe_mittel,
        Oben = farbe_mittel
      )),
      `custom-area-fills` = list(
        list(
          from = "Unten",
          to = "Oben",
          color = farbe_band,
          opacity = 1,
          interpolation = "linear"
        )
      ),
      # Bei null beginnen: Die Ausdehnung ist eine Fläche, kein Index
      `custom-range-y` = list("0", ""),
      `y-grid` = "on",
      `y-grid-format` = "0",
      `y-grid-labels` = "inside",
      `y-grid-label-align` = "left",
      `tooltip-number-format` = "0.0",
      # Tageswerte: Ohne eigenes Format zeigt der Tooltip nur, was an der
      # Achse steht (Monat oder Jahr)
      `tooltip-x-format` = "D. MMMM YYYY",
      `value-labels-format` = "0.0",
      plotHeightMode = "fixed",
      plotHeightFixed = 300L
    )
  )

  # Nach dem ersten Lauf gehören Titel und Untertitel Robin
  titel <- einstellung$titel
  gibt_es_schon <- !is.null(dw_folder_key_index(dw_dir, api_key)[[einstellung$key]])
  if (gibt_es_schon) {
    titel <- NULL
    metadata$describe$intro <- NULL
  }

  chart_id <- dw_create_or_update(
    key = einstellung$key,
    dw_dir = dw_dir,
    title = titel,
    type = "d3-lines",
    data = eis_dw,
    metadata = metadata,
    theme = vorlage$theme,
    # Robin veröffentlicht selbst, sobald der Titel steht
    publish = FALSE,
    api_key = api_key,
    script = "R/dw_meereis.R"
  )

  # Sprache gilt nicht über metadata, sondern als eigenes Feld am Chart
  if (!dw_dry_run()) {
    dw_edit_chart(chart_id, list(language = vorlage$language), api_key)
  }

  message("Chart-ID ", region, " für .github/workflows/meereis.yaml: ", chart_id)
}
