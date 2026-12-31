library(dplyr)
library(readr)
library(lubridate)
library(zoo)
library(openxlsx)
library(ggplot2)
library(tidyr)

# ---------------------------------------------------------
# 1. Yeni ????kt?? klas??r?? (4. A??ama: Excel, CSV ve Grafikler)
# ---------------------------------------------------------
stage4_dir <- file.path(getwd(), "Outputs", "Stage4_Precipitation_Indices")
fig_dir    <- file.path(stage4_dir, "Figures_EN")
dir.create(stage4_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)

# Temizlenmi?? g??nl??k veriyi oku
clean_path <- file.path(getwd(), "Data", "Clean", "All_Provinces_Clean_Daily.csv")
stopifnot(file.exists(clean_path))

clean_df <- read_csv(clean_path, show_col_types = FALSE) %>%
  mutate(
    date = as.Date(date),
    year = year(date),
    province_en = recode(
      province,
      "Ad??yaman"  = "Adiyaman",
      "Batman"    = "Batman",
      "Diyarbak??r"= "Diyarbakir",
      "Gaziantep" = "Gaziantep",
      "Kilis"     = "Kilis",
      "Mardin"    = "Mardin",
      "Siirt"     = "Siirt",
      "????rnak"    = "Sirnak",
      "??anl??urfa" = "Sanliurfa"
    )
  ) %>%
  filter(between(year, 1981, 2025))

# ---------------------------------------------------------
# 2. Ard??????k kurak/ya??????l?? d??nem (CDD / CWD) yard??mc??s??
# ---------------------------------------------------------
max_spell_na_safe <- function(rr, cond_fun) {
  if (all(is.na(rr))) return(NA_real_)
  flag <- ifelse(is.na(rr), NA_integer_, ifelse(cond_fun(rr), 1L, 0L))
  rle_x <- rle(flag)
  idx <- which(!is.na(rle_x$values) & rle_x$values == 1L)
  if (length(idx) == 0) return(0)
  max(rle_x$lengths[idx])
}

# ---------------------------------------------------------
# 3. ??l ve y??l baz??nda y??ll??k ya?????? indeksleri (1981-2025)
# ---------------------------------------------------------
min_completeness <- 0.90

annual_indices <- clean_df %>%
  arrange(province_en, date) %>%
  group_by(province_en) %>%
  mutate(rx5_day = zoo::rollsum(PRECTOTCORR_qc, k = 5, fill = NA_real_, align = "right")) %>%
  ungroup() %>%
  group_by(province, province_en, year) %>%
  summarise(
    total_days      = n(),
    valid_days      = sum(!is.na(PRECTOTCORR_qc)),
    completeness    = valid_days / total_days,
    PRCPTOT         = if_else(completeness >= min_completeness, sum(PRECTOTCORR_qc, na.rm = TRUE), NA_real_),
    R1mm            = if_else(completeness >= min_completeness, sum(PRECTOTCORR_qc >= 1.0, na.rm = TRUE), NA_real_),
    R10mm           = if_else(completeness >= min_completeness, sum(PRECTOTCORR_qc >= 10.0, na.rm = TRUE), NA_real_),
    R20mm           = if_else(completeness >= min_completeness, sum(PRECTOTCORR_qc >= 20.0, na.rm = TRUE), NA_real_),
    RX1day          = if_else(completeness >= min_completeness, max(PRECTOTCORR_qc, na.rm = TRUE), NA_real_),
    RX5day          = if_else(completeness >= min_completeness, max(rx5_day, na.rm = TRUE), NA_real_),
    CDD             = if_else(completeness >= min_completeness, max_spell_na_safe(PRECTOTCORR_qc, function(x) x < 1.0), NA_real_),
    CWD             = if_else(completeness >= min_completeness, max_spell_na_safe(PRECTOTCORR_qc, function(x) x >= 1.0), NA_real_),
    .groups = "drop"
  ) %>%
  mutate(
    SDII = if_else(!is.na(R1mm) & R1mm > 0, PRCPTOT / R1mm, NA_real_),
    completeness_pct = round(100 * completeness, 2)
  ) %>%
  arrange(province_en, year)

# ??l bazl?? ??zet tablo (Excel i??in)
summary_stats <- annual_indices %>%
  group_by(province, province_en) %>%
  summarise(
    across(
      c(R1mm, R10mm, R20mm, SDII, RX1day, RX5day, PRCPTOT, CDD, CWD),
      list(mean = ~mean(.x, na.rm = TRUE), sd = ~sd(.x, na.rm = TRUE), max = ~max(.x, na.rm = TRUE)),
      .names = "{.col}_{.fn}"
    ),
    .groups = "drop"
  )

# ---------------------------------------------------------
# 4. CSV ve Excel ????kt??lar??
# ---------------------------------------------------------
write_csv(annual_indices, file.path(stage4_dir, "Annual_Precipitation_Indices_1981_2025.csv"))
write_csv(summary_stats,  file.path(stage4_dir, "Annual_Indices_Summary_By_Province.csv"))

wb <- createWorkbook()
header_style <- createStyle(textDecoration = "bold", fgFill = "#1B365D", fontColour = "#FFFFFF", halign = "center")

addWorksheet(wb, "Summary_Stats")
writeData(wb, "Summary_Stats", summary_stats, headerStyle = header_style)
setColWidths(wb, "Summary_Stats", cols = 1:ncol(summary_stats), widths = "auto")

addWorksheet(wb, "All_Provinces_Annual")
writeData(wb, "All_Provinces_Annual", annual_indices, headerStyle = header_style)
setColWidths(wb, "All_Provinces_Annual", cols = 1:ncol(annual_indices), widths = "auto")

for (prov in sort(unique(annual_indices$province_en))) {
  sub_tbl <- annual_indices %>% filter(province_en == prov)
  addWorksheet(wb, prov)
  writeData(wb, prov, sub_tbl, headerStyle = header_style)
  setColWidths(wb, prov, cols = 1:ncol(sub_tbl), widths = "auto")
}

excel_path <- file.path(stage4_dir, "Southeastern_Turkey_Annual_Indices_1981_2025.xlsx")
saveWorkbook(wb, excel_path, overwrite = TRUE)

# ---------------------------------------------------------
# 5. Makale tarz?? ??ngilizce grafikler (ggplot2)
# ---------------------------------------------------------
theme_paper <- function() {
  theme_bw(base_size = 10.5, base_family = "sans") +
    theme(
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(color = "#E5E7EB", linewidth = 0.35),
      strip.background = element_rect(fill = "#F3F4F6", color = "#374151", linewidth = 0.6),
      strip.text = element_text(face = "bold", size = 9.5, color = "#111827"),
      plot.title = element_text(face = "bold", size = 13, color = "#111827"),
      plot.subtitle = element_text(size = 9.5, color = "#4B5563"),
      plot.caption = element_text(size = 8, color = "#6B7280", hjust = 0),
      axis.title = element_text(face = "bold", size = 10),
      axis.text = element_text(color = "#1F2937"),
      legend.position = "top",
      legend.title = element_text(face = "bold", size = 9),
      plot.margin = margin(10, 12, 10, 10)
    )
}

plot_index_panel <- function(df, col_name, title_en, subtitle_en, y_lab_en, file_name, line_col = "#1B4F72") {
  p <- ggplot(df, aes(x = year, y = .data[[col_name]])) +
    geom_line(color = line_col, linewidth = 0.65) +
    geom_point(color = line_col, size = 0.9, alpha = 0.75) +
    geom_smooth(method = "lm", se = TRUE, color = "#B03A2E", fill = "#E6B0AA",
                alpha = 0.25, linewidth = 0.65, linetype = "dashed") +
    facet_wrap(~province_en, scales = "free_y", ncol = 3) +
    scale_x_continuous(breaks = seq(1985, 2025, by = 10)) +
    labs(
      title = title_en,
      subtitle = subtitle_en,
      x = "Year",
      y = y_lab_en,
      caption = "Source: NASA POWER (PRECTOTCORR), 1981-2025. Dashed red line indicates OLS linear fit with 95% CI."
    ) +
    theme_paper()
  
  ggsave(file.path(fig_dir, file_name), plot = p, width = 12, height = 8.2, dpi = 300)
  p
}

p_prc <- plot_index_panel(annual_indices, "PRCPTOT",
                          "Annual Total Precipitation (PRCPTOT)",
                          "Southeastern Anatolia, Turkey (1981-2025) - Wet-day accumulation (RR >= 1.0 mm)",
                          "PRCPTOT (mm)", "Fig01_PRCPTOT_annual.png", "#1B4F72")

plot_index_panel(annual_indices, "R1mm",
                 "Annual Wet Days Frequency (R1mm)",
                 "Number of days with daily precipitation >= 1.0 mm",
                 "Frequency (days/year)", "Fig02_R1mm_wet_days.png", "#2E6B62")

plot_index_panel(annual_indices, "R10mm",
                 "Heavy Precipitation Days (R10mm)",
                 "Number of days with daily precipitation >= 10.0 mm",
                 "Frequency (days/year)", "Fig03_R10mm_heavy_days.png", "#2874A6")

plot_index_panel(annual_indices, "R20mm",
                 "Very Heavy Precipitation Days (R20mm)",
                 "Number of days with daily precipitation >= 20.0 mm",
                 "Frequency (days/year)", "Fig04_R20mm_very_heavy_days.png", "#1F618D")

plot_index_panel(annual_indices, "SDII",
                 "Simple Daily Intensity Index (SDII)",
                 "Mean precipitation per wet day (PRCPTOT / R1mm)",
                 "Intensity (mm/day)", "Fig05_SDII_intensity.png", "#7D3C98")

plot_index_panel(annual_indices, "RX1day",
                 "Maximum 1-Day Precipitation (RX1day)",
                 "Annual maximum daily precipitation extremes",
                 "Maximum (mm)", "Fig06_RX1day_extreme.png", "#9A2A2A")

plot_index_panel(annual_indices, "RX5day",
                 "Maximum 5-Day Precipitation (RX5day)",
                 "Annual maximum consecutive 5-day precipitation totals",
                 "Maximum (mm)", "Fig07_RX5day_extreme.png", "#8E44AD")

plot_index_panel(annual_indices, "CDD",
                 "Consecutive Dry Days (CDD)",
                 "Maximum annual spell length with daily precipitation < 1.0 mm",
                 "Spell length (days)", "Fig08_CDD_dry_spells.png", "#B7791F")

plot_index_panel(annual_indices, "CWD",
                 "Consecutive Wet Days (CWD)",
                 "Maximum annual spell length with daily precipitation >= 1.0 mm",
                 "Spell length (days)", "Fig09_CWD_wet_spells.png", "#1E8449")

# ??oklu indeks ??s?? haritas?? (9 il x 9 indeks ortalama)
heat_df <- summary_stats %>%
  select(province_en, ends_with("_mean")) %>%
  pivot_longer(-province_en, names_to = "index", values_to = "mean_val") %>%
  mutate(index = sub("_mean$", "", index)) %>%
  group_by(index) %>%
  mutate(z_score = as.numeric(scale(mean_val))) %>%
  ungroup()

p_heat <- ggplot(heat_df, aes(x = index, y = reorder(province_en, z_score), fill = z_score)) +
  geom_tile(color = "white", linewidth = 0.6) +
  geom_text(aes(label = round(mean_val, 1)), size = 3, color = "#111827") +
  scale_fill_gradient2(low = "#D9822B", mid = "#F9FAFB", high = "#1B4F72", midpoint = 0, name = "Z-score") +
  labs(
    title = "Spatial Comparison of Mean Annual Precipitation Indices (1981-2025)",
    subtitle = "Cell labels show long-term means; color shading shows standardized cross-province z-scores",
    x = "ETCCDI Precipitation Index",
    y = "Province"
  ) +
  theme_paper() +
  theme(panel.grid = element_blank())

ggsave(file.path(fig_dir, "Fig10_Provincial_Heatmap_EN.png"), plot = p_heat, width = 10.5, height = 6.2, dpi = 300)

# ---------------------------------------------------------
# 6. Yeni pencere a??: Klas??r + iste??e ba??l?? grafik penceresi
# ---------------------------------------------------------
if (.Platform$OS.type == "windows") {
  shell.exec(normalizePath(stage4_dir))
} else if (Sys.info()[["sysname"]] == "Darwin") {
  system2("open", shQuote(stage4_dir))
} else {
  system2("xdg-open", shQuote(stage4_dir))
}

# R i??inde yeni bir grafik penceresinde ??rnek paneli g??ster
if (interactive()) {
  dev.new(width = 11, height = 7.5)
  print(p_prc)
}

message("Tamamland?? -> ", stage4_dir)