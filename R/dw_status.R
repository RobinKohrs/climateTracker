# Zeigt, was an den Grafiken im Ordner noch offen ist:
# Titel-Platzhalter, nicht veröffentlicht, kein Skript.
# Starten mit: LC_ALL=en_US.UTF-8 Rscript R/dw_status.R
devtools::load_all("/Users/rk/projects/personal/r/dw")

api_key <- dw_key_dst()
dw_dir <- 287864

print(dw_status(dw_dir, api_key))
