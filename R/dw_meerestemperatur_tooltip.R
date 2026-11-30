# Grafik: Meeresoberfläche pro Tag, nur das Datum im Tooltip
# Chart:  https://app.datawrapper.de/chart/EsGwu/
# Ordner: 287864
#
# Die Grafik ist im Editor gebaut. Dieses Skript setzt ein einziges Feld:
# Der Tooltip soll den Tag nennen, nicht nur den Monat.
#
# Starten mit: LC_ALL=en_US.UTF-8 Rscript R/dw_meerestemperatur_tooltip.R

devtools::load_all("/Users/rk/projects/personal/r/dw")

api_key <- dw_key_dst()
chart_id <- "EsGwu"

chart <- dw_fetch_chart(chart_id, api_key)

# Ohne eigenes Format übernimmt der Tooltip das der Achse ("MMMM", also nur
# den Monat). Kein Jahr: Jede Linie ist ein Jahr, die Achse ein Musterjahr.
chart <- dw_set_prop(
  chart,
  "metadata.visualize.tooltip-x-format" = "D. MMMM"
)

# dw_push_updates() kennt DW_DRY_RUN nicht
if (dw_dry_run()) {
  str(dw_diff_lists(chart$properties, chart$original_properties))
} else {
  dw_push_updates(chart, confirm = FALSE)
  dw_publish(chart_id, api_key)
}
