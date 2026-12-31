library(nasapower)
library(dplyr)
library(purrr)
library(readr)
library(lubridate)
library(tibble)
library(tidyr)
library(zoo)
library(openxlsx)
library(trend)
library(ggplot2)

# 0. ??al????ma dizini ve klas??rler (dosyalar ba??ka yerdeyse base_dir'i de??i??tir)
base_dir <- getwd()
raw_dir     <- file.path(base_dir, "Data/Raw")
clean_dir   <- file.path(base_dir, "Data/Clean")
tables_dir  <- file.path(base_dir, "Outputs/Tables")
figures_dir <- file.path(base_dir, "Outputs/Figures")

dir.create(raw_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(clean_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(tables_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(figures_dir, recursive = TRUE, showWarnings = FALSE)

start_date <- as.Date("1981-01-01")
end_date   <- as.Date("2025-12-31")
expected_calendar <- tibble(date = seq.Date(start_date, end_date, by = "day"))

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

# 2. A??AMA: NASA POWER indirme
download_log <- pmap_dfr(provinces_tbl, function(province, file_slug, lat, lon) {
  message(sprintf("??ndiriliyor: %s", province))
  raw_obj <- nasapower::get_power(
    community = "ag",
    pars = "PRECTOTCORR",
    temporal = "daily",
    lonlat = c(lon, lat),
    dates = c(as.character(start_date), as.character(end_date))
  )
  
  api_units <- if (!is.null(attr(raw_obj, "units"))) {
    paste(unlist(attr(raw_obj, "units")), collapse = ",")
  } else {
    "mm/day"
  }
  
  df <- as_tibble(raw_obj) %>%
    mutate(
      date = make_date(YEAR, MM, DD),
      PRECTOTCORR = as.numeric(PRECTOTCORR),
      province = province,
      file_slug = file_slug,
      api_units = api_units
    ) %>%
    select(province, file_slug, date, YEAR, MM, DD, LON, LAT, PRECTOTCORR, api_units) %>%
    arrange(date)
  
  write_csv(df, file.path(raw_dir, paste0(file_slug, "_Daily_Precipitation.csv")))
  Sys.sleep(1.2)
  
  tibble(
    province = province,
    rows = nrow(df),
    min_date = min(df$date, na.rm = TRUE),
    max_date = max(df$date, na.rm = TRUE),
    api_units = api_units
  )
})

all_raw <- map_dfr(provinces_tbl$file_slug, function(slug) {
  read_csv(file.path(raw_dir, paste0(slug, "_Daily_Precipitation.csv")), show_col_types = FALSE)
})
write_csv(all_raw, file.path(raw_dir, "All_Provinces_Daily_Precipitation.csv"))
write_csv(download_log, file.path(raw_dir, "Download_Verification_Log.csv"))

# 3. A??AMA: Kalite kontrol ve temizleme (eksik g??nler NA kal??r, 0 yap??lmaz)
qc_list <- map(provinces_tbl$province, function(prov) {
  sub_raw <- all_raw %>%
    filter(province == prov, between(date, start_date, end_date)) %>%
    arrange(date, desc(!is.na(PRECTOTCORR) & PRECTOTCORR > -900)) %>%
    distinct(date, .keep_all = TRUE)
  
  sub_full <- expected_calendar %>%
    left_join(sub_raw, by = "date") %>%
    mutate(
      province = prov,
      file_slug = coalesce(file_slug, provinces_tbl$file_slug[match(prov, provinces_tbl$province)]),
      year = year(date),
      month = month(date),
      day = day(date),
      is_missing_dt = is.na(PRECTOTCORR),
      is_neg_or_nodata = !is.na(PRECTOTCORR) & PRECTOTCORR < 0,
      is_extreme_hi = !is.na(PRECTOTCORR) & PRECTOTCORR > 100,
      PRECTOTCORR_qc = if_else(is_missing_dt | is_neg_or_nodata, NA_real_, PRECTOTCORR),
      wet_day = case_when(
        is.na(PRECTOTCORR_qc) ~ NA_integer_,
        PRECTOTCORR_qc >= 1.0  ~ 1L,
        TRUE                   ~ 0L
      )
    )
  
  slug <- unique(na.omit(sub_full$file_slug))[1]
  write_csv(sub_full, file.path(clean_dir, paste0(slug, "_Clean_Daily.csv")))
  
  list(
    clean = sub_full,
    summary = tibble(
      province = prov,
      valid_days = sum(!is.na(sub_full$PRECTOTCORR_qc)),
      missing_days = sum(is.na(sub_full$PRECTOTCORR_qc)),
      completeness_pct = round(100 * sum(!is.na(sub_full$PRECTOTCORR_qc)) / nrow(sub_full), 2),
      extreme_gt100mm = sum(sub_full$is_extreme_hi),
      max_rr_mm = suppressWarnings(max(sub_full$PRECTOTCORR_qc, na.rm = TRUE))
    ),
    extreme = sub_full %>% filter(is_extreme_hi) %>% select(province, date, PRECTOTCORR_qc)
  )
})

clean_all <- map_dfr(qc_list, "clean") %>% arrange(province, date)
qc_summary <- map_dfr(qc_list, "summary")
extreme_audit <- map_dfr(qc_list, "extreme")

write_csv(clean_all, file.path(clean_dir, "All_Provinces_Clean_Daily.csv"))
write_csv(qc_summary, file.path(tables_dir, "QC_Summary_Table.csv"))
write_csv(extreme_audit, file.path(tables_dir, "Extreme_High_RR_Audit.csv"))

# 4-6. A??AMALAR: Y??ll??k ve mevsimsel indeksler
max_spell <- function(rr, cond_fun) {
  if (all(is.na(rr))) return(NA_real_)
  rle_x <- rle(if_else(is.na(rr), NA_integer_, if_else(cond_fun(rr), 1L, 0L)))
  idx <- which(!is.na(rle_x$values) & rle_x$values == 1L)
  if (length(idx) == 0) return(0)
  max(rle_x$lengths[idx])
}

calc_indices <- function(df, grp, min_comp = 0.90) {
  df %>%
    mutate(rx5 = zoo::rollsum(PRECTOTCORR_qc, k = 5, fill = NA_real_, align = "right")) %>%
    group_by(across(all_of(grp))) %>%
    summarise(
      comp_ratio = sum(!is.na(PRECTOTCORR_qc)) / n(),
      PRCPTOT = if_else(comp_ratio >= min_comp, sum(PRECTOTCORR_qc, na.rm = TRUE), NA_real_),
      R1mm    = if_else(comp_ratio >= min_comp, sum(PRECTOTCORR_qc >= 1.0, na.rm = TRUE), NA_real_),
      R10mm   = if_else(comp_ratio >= min_comp, sum(PRECTOTCORR_qc >= 10.0, na.rm = TRUE), NA_real_),
      R20mm   = if_else(comp_ratio >= min_comp, sum(PRECTOTCORR_qc >= 20.0, na.rm = TRUE), NA_real_),
      RX1day  = if_else(comp_ratio >= min_comp, max(PRECTOTCORR_qc, na.rm = TRUE), NA_real_),
      RX5day  = if_else(comp_ratio >= min_comp, max(rx5, na.rm = TRUE), NA_real_),
      CDD     = if_else(comp_ratio >= min_comp, max_spell(PRECTOTCORR_qc, function(x) x < 1.0), NA_real_),
      CWD     = if_else(comp_ratio >= min_comp, max_spell(PRECTOTCORR_qc, function(x) x >= 1.0), NA_real_),
      .groups = "drop"
    ) %>%
    mutate(SDII = if_else(!is.na(R1mm) & R1mm > 0, PRCPTOT / R1mm, NA_real_))
}

annual_idx <- calc_indices(clean_all, c("province", "year"))
seasonal_idx <- clean_all %>%
  mutate(
    season = case_when(
      month %in% c(12, 1, 2) ~ "K????",
      month %in% c(3, 4, 5)  ~ "??lkbahar",
      month %in% c(6, 7, 8)  ~ "Yaz",
      TRUE                   ~ "Sonbahar"
    ),
    season_year = if_else(month == 12, year + 1L, year)
  ) %>%
  filter(between(season_year, 1981, 2025)) %>%
  calc_indices(c("province", "season_year", "season"))

write_csv(annual_idx, file.path(tables_dir, "Annual_Precipitation_Indices_1981_2025.csv"))
write_csv(seasonal_idx, file.path(tables_dir, "Seasonal_Precipitation_Indices_1981_2025.csv"))

wb <- createWorkbook()
addWorksheet(wb, "Annual_Indices"); writeData(wb, "Annual_Indices", annual_idx)
addWorksheet(wb, "Seasonal_Indices"); writeData(wb, "Seasonal_Indices", seasonal_idx)
saveWorkbook(wb, file.path(tables_dir, "Precipitation_Indices_1981_2025.xlsx"), overwrite = TRUE)

# 7-9. A??AMALAR: Mann-Kendall, Sen's Slope, Pettitt
idx_cols <- c("PRCPTOT", "R1mm", "R10mm", "R20mm", "SDII", "RX1day", "RX5day", "CDD", "CWD")
stats_all <- map_dfr(unique(annual_idx$province), function(prov) {
  sub_p <- annual_idx %>% filter(province == prov) %>% arrange(year)
  map_dfr(idx_cols, function(idx) {
    keep <- !is.na(sub_p[[idx]])
    y <- sub_p$year[keep]; v <- sub_p[[idx]][keep]; n <- length(v)
    mk <- trend::mk.test(v); sen <- trend::sens.slope(v); pt <- trend::pettitt.test(v)
    cp_idx <- as.integer(pt$estimate)
    tibble(
      province = prov, index = idx,
      mk_S = as.numeric(mk$estimates["S"]), mk_Z = as.numeric(mk$statistic),
      mk_p = mk$p.value, mk_sig = mk$p.value < 0.05,
      lag1_acf = suppressWarnings(as.numeric(stats::acf(v, lag.max = 1, plot = FALSE)$acf[2])),
      sen_slope = as.numeric(sen$estimates),
      pettitt_year = y[cp_idx], pettitt_U = as.numeric(pt$statistic), pettitt_p = pt$p.value,
      mean_pre = mean(v[seq_len(cp_idx)]), mean_post = mean(v[(cp_idx + 1):n]),
      shift_diff = mean(v[(cp_idx + 1):n]) - mean(v[seq_len(cp_idx)])
    )
  })
})

write_csv(stats_all, file.path(tables_dir, "Trends_And_Changepoints_All.csv"))

# 10-11. A??AMALAR: Kar????la??t??rma ve PNG grafikleri
prov_comp <- annual_idx %>%
  group_by(province) %>%
  summarise(across(all_of(idx_cols), list(mean = ~mean(.x, na.rm = TRUE), sd = ~sd(.x, na.rm = TRUE)), .names = "{.col}_{.fn}"), .groups = "drop")
write_csv(prov_comp, file.path(tables_dir, "Nine_Provinces_Comparison.csv"))

for (idx in idx_cols) {
  p <- ggplot(annual_idx, aes(x = year, y = .data[[idx]])) +
    geom_line(linewidth = 0.6, color = "#1f4e78") +
    geom_smooth(method = "lm", se = FALSE, linetype = "dashed", color = "#b22222") +
    facet_wrap(~province, scales = "free_y", ncol = 3) +
    labs(title = paste(idx, "Zaman Serisi (1981???2025)"), x = "Y??l", y = idx) +
    theme_minimal(base_size = 11)
  ggsave(file.path(figures_dir, paste0(idx, "_timeseries.png")), p, width = 12, height = 8, dpi = 300)
}

p_sen <- ggplot(stats_all, aes(x = reorder(province, sen_slope), y = sen_slope, fill = mk_sig)) +
  geom_col() + geom_hline(yintercept = 0) + coord_flip() +
  facet_wrap(~index, scales = "free_x", ncol = 3) +
  labs(title = "Sen E??imi Kar????la??t??rmas??", x = NULL, y = "Sen's Slope/y??l", fill = "p < 0.05") +
  theme_minimal(base_size = 10)
ggsave(file.path(figures_dir, "Sens_Slope_Comparison.png"), p_sen, width = 12, height = 8, dpi = 300)

p_pet <- ggplot(stats_all, aes(x = pettitt_year, y = province, color = mk_sig)) +
  geom_point(size = 2.6) + facet_wrap(~index, ncol = 3) +
  labs(title = "Pettitt K??r??lma Y??llar??", x = "Y??l", y = NULL, color = "MK p < 0.05") +
  theme_minimal(base_size = 10)
ggsave(file.path(figures_dir, "Pettitt_Changepoints.png"), p_pet, width = 12, height = 7, dpi = 300)

message("Bitti! ????kt??lar: Outputs/Tables ve Outputs/Figures")