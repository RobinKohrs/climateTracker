# Grafiken: Datum im Tooltip für CO₂
# Chart:   https://app.datawrapper.de/chart/NG0V1/ (CO₂ pro Monat)
# Die Tagesgrafiken setzt R/dw_tageskurven.R mit.
# Ordner:  467773 (ClimateTracker/Treibhausgase)
#
# Die Grafiken sind im Editor gebaut oder dort weiterbearbeitet. Dieses
# Skript setzt je Grafik ein einziges Feld und veröffentlicht neu.
#
# Starten mit: LC_ALL=en_US.UTF-8 Rscript R/dw_tooltip_datum.R

devtools::load_all("/Users/rk/projects/personal/r/dw")

api_key <- dw_key_dst()

# Ohne eigenes Format übernimmt der Tooltip das der Achse, also oft nur den
# Monat oder das Jahr.
formate <- c(
  NG0V1 = "MMMM YYYY"
)

for (chart_id in names(formate)) {
  chart <- dw_fetch_chart(chart_id, api_key)
  chart <- dw_set_prop(
    chart,
    "metadata.visualize.tooltip-x-format" = formate[[chart_id]]
  )
  aenderung <- dw_diff_lists(chart$properties, chart$original_properties)

  if (length(aenderung) == 0) {
    message(chart_id, ": schon gesetzt, nichts zu tun")
    next
  }

  # dw_push_updates() kennt DW_DRY_RUN nicht
  if (dw_dry_run()) {
    message(chart_id, " würde sich ändern:")
    str(aenderung)
  } else {
    dw_push_updates(chart, confirm = FALSE)
    dw_publish(chart_id, api_key)
    message(chart_id, ": Tooltip-Format gesetzt und neu veröffentlicht")
  }
}
