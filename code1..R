library(nasapower)
library(dplyr)
library(purrr)
library(readr)
library(lubridate)
library(tibble)

# Klas??r yap??s??
raw_dir <- "Data/Raw"
dir.create(raw_dir, recursive = TRUE, showWarnings = FALSE)

# 1. Dokuz ilin koordinatlar?? ve dosya adlar??
provinces_tbl <- tribble(
  ~province,    ~file_slug,   ~lat,    ~lon,
  "Ad??yaman",   "Adiyaman",   37.7648, 38.2786,
  "Batman",     "Batman",     37.8812, 41.1351,
  "Diyarbak??r", "Diyarbakir", 37.9144, 40.2306,
  "Gaziantep",  "Gaziantep",  37.0662, 37.3833,
  "Kilis",      "Kilis",      36.7184, 37.1212,
  "Mardin",     "Mardin",     37.3212, 40.7245,
  "Siirt",      "Siirt",      37.9333, 41.9500,
  "????rnak",     "Sirnak",     37.4187, 42.4918,
  "??anl??urfa",  "Sanliurfa",  37.1591, 38.7969
)

# 2. Tek bir il i??in NASA POWER verisini indirme ve do??rulama fonksiyonu
download_power_province <- function(province, file_slug, lat, lon,
                                    start_date = "1980-12-01",
                                    end_date   = "2025-12-31") {
  message(sprintf("??ndiriliyor: %s (%.4f, %.4f)", province, lat, lon))
  
  raw_obj <- nasapower::get_power(
    community = "ag",
    pars = "PRECTOTCORR",
    temporal = "daily",
    lonlat = c(lon, lat),
    dates = c(start_date, end_date)
  )
  
  # API'nin d??nd??rd?????? ger??ek parametre ve birim meta bilgisini yakala
  api_param <- if (!is.null(attr(raw_obj, "parameters"))) {
    paste(names(attr(raw_obj, "parameters")), collapse = ",")
  } else {
    "PRECTOTCORR"
  }
  
  api_units <- if (!is.null(attr(raw_obj, "units"))) {
    paste(unlist(attr(raw_obj, "units")), collapse = ",")
  } else {
    "unknown"
  }
  
  df <- as_tibble(raw_obj) %>%
    mutate(
      date = make_date(YEAR, MM, DD),
      PRECTOTCORR = as.numeric(PRECTOTCORR),
      province = province,
      file_slug = file_slug,
      requested_lat = lat,
      requested_lon = lon,
      api_param = api_param,
      api_units = api_units
    ) %>%
    select(
      province, file_slug, date, YEAR, MM, DD,
      LON, LAT, requested_lat, requested_lon,
      PRECTOTCORR, api_param, api_units
    ) %>%
    arrange(date)
  
  # ??l bazl?? CSV kayd??
  out_path <- file.path(raw_dir, paste0(file_slug, "_Daily_Precipitation.csv"))
  write_csv(df, out_path)
  
  # K??sa do??rulama ??zeti
  tibble(
    province = province,
    file_path = out_path,
    rows = nrow(df),
    min_date = min(df$date, na.rm = TRUE),
    max_date = max(df$date, na.rm = TRUE),
    na_count = sum(is.na(df$PRECTOTCORR)),
    minus999_count = sum(df$PRECTOTCORR <= -900, na.rm = TRUE),
    api_units = unique(df$api_units)[1]
  )
}

# 3. T??m illeri s??rayla indir (rate-limit dostu k??????k bekleme ile)
download_log <- pmap_dfr(provinces_tbl, function(province, file_slug, lat, lon) {
  res <- download_power_province(province, file_slug, lat, lon)
  Sys.sleep(1.5)
  res
})

# 4. Birle??tirilmi?? CSV olu??tur
all_daily <- map_dfr(download_log$file_path, ~read_csv(.x, show_col_types = FALSE))
write_csv(all_daily, file.path(raw_dir, "All_Provinces_Daily_Precipitation.csv"))

# ??ndirme logunu da kaydet
write_csv(download_log, file.path(raw_dir, "Download_Verification_Log.csv"))
print(download_log)