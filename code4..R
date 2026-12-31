library(dplyr)
library(readr)
library(tidyr)
library(openxlsx)
library(ggplot2)
library(scales)

# ---------------------------------------------------------
# 1. Yeni ????kt?? klas??r?? (5. A??ama)
# ---------------------------------------------------------
stage5_dir <- file.path(getwd(), "Outputs", "Stage5_Annual_Variability")
fig_prov_dir <- file.path(stage5_dir, "Figures_EN", "By_Province")
fig_comp_dir <- file.path(stage5_dir, "Figures_EN", "Comparisons")

dir.create(stage5_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(fig_prov_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(fig_comp_dir, recursive = TRUE, showWarnings = FALSE)

# 4. A??ama ????kt??s??n?? bul
candidates <- c(
  file.path(getwd(), "Outputs", "Stage4_Precipitation_Indices", "Annual_Precipitation_Indices_1981_2025.csv"),
  file.path(getwd(), "Outputs", "Tables", "Annual_Precipitation_Indices_1981_2025.csv")
)
annual_path <- candidates[file.exists(candidates)][1]
if (is.na(annual_path)) {
  stop("Annual_Precipitation_Indices_1981_2025.csv bulunamadi. Once 4. Asama ciktisini uretin.")
}

annual_df <- read_csv(annual_path, show_col_types = FALSE) %>%
  mutate(
    year = as.integer(year),
    province_en = if ("province_en" %in% names(.)) {
      province_en
    } else {
      recode(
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
    }
  ) %>%
  filter(between(year, 1981, 2025))

core_indices <- c("PRCPTOT", "R1mm", "R10mm", "R20mm", "SDII", "RX1day", "RX5day", "CDD", "CWD")
present_indices <- intersect(core_indices, names(annual_df))

# ---------------------------------------------------------
# 2. Y??ll??k istatistiksel ??zet tablolar??
# ---------------------------------------------------------
# 2a. ??l bazl?? 1981-2025 istatistiksel ??zet (mean, sd, cv, median, iqr, min, max, p10, p90, anomalies)
prov_stats <- annual_df %>%
  pivot_longer(cols = all_of(present_indices), names_to = "index", values_to = "value") %>%
  group_by(province, province_en, index) %>%
  summarise(
    n_valid   = sum(!is.na(value)),
    mean_val  = mean(value, na.rm = TRUE),
    sd_val    = sd(value, na.rm = TRUE),
    cv_pct    = if_else(mean_val != 0, 100 * sd_val / abs(mean_val), NA_real_),
    median_val= median(value, na.rm = TRUE),
    iqr_val   = IQR(value, na.rm = TRUE),
    min_val   = suppressWarnings(min(value, na.rm = TRUE)),
    min_year  = year[which.min(value)],
    max_val   = suppressWarnings(max(value, na.rm = TRUE)),
    max_year  = year[which.max(value)],
    p10_val   = quantile(value, 0.10, na.rm = TRUE, names = FALSE),
    p90_val   = quantile(value, 0.90, na.rm = TRUE, names = FALSE),
    .groups = "drop"
  ) %>%
  mutate(index = factor(index, levels = core_indices)) %>%
  arrange(province_en, index)

# 2b. Y??l bazl?? b??lgesel (9 il) ??zet
regional_annual_stats <- annual_df %>%
  pivot_longer(cols = all_of(present_indices), names_to = "index", values_to = "value") %>%
  group_by(year, index) %>%
  summarise(
    n_provinces  = sum(!is.na(value)),
    reg_mean     = mean(value, na.rm = TRUE),
    reg_sd       = sd(value, na.rm = TRUE),
    reg_min      = suppressWarnings(min(value, na.rm = TRUE)),
    reg_max      = suppressWarnings(max(value, na.rm = TRUE)),
    .groups = "drop"
  ) %>%
  mutate(index = factor(index, levels = core_indices)) %>%
  arrange(index, year)

# 2c. Anomali ve 5 y??ll??k hareketli ortalama tablosu
annual_anomalies <- annual_df %>%
  pivot_longer(cols = all_of(present_indices), names_to = "index", values_to = "value") %>%
  group_by(province_en, index) %>%
  arrange(year, .by_group = TRUE) %>%
  mutate(
    clim_mean = mean(value, na.rm = TRUE),
    anomaly   = value - clim_mean,
    roll5_mean = zoo::rollmean(value, k = 5, fill = NA_real_, align = "center")
  ) %>%
  ungroup()

write_csv(prov_stats,            file.path(stage5_dir, "Stage5_Province_Summary_Stats.csv"))
write_csv(regional_annual_stats, file.path(stage5_dir, "Stage5_Regional_Annual_Stats.csv"))
write_csv(annual_anomalies,      file.path(stage5_dir, "Stage5_Annual_Anomalies_Roll5.csv"))

# ??ok sayfal?? Excel ????kt??s??
wb <- createWorkbook()
hdr <- createStyle(textDecoration = "bold", fgFill = "#16324F", fontColour = "#FFFFFF", halign = "center")
num_fmt <- createStyle(numFmt = "0.00")

addWorksheet(wb, "Province_Summary")
writeData(wb, "Province_Summary", prov_stats, headerStyle = hdr)
addStyle(wb, "Province_Summary", num_fmt, rows = 2:(nrow(prov_stats) + 1), cols = 4:14, gridExpand = TRUE)
setColWidths(wb, "Province_Summary", cols = 1:ncol(prov_stats), widths = "auto")

addWorksheet(wb, "Regional_Annual")
writeData(wb, "Regional_Annual", regional_annual_stats, headerStyle = hdr)
setColWidths(wb, "Regional_Annual", cols = 1:ncol(regional_annual_stats), widths = "auto")

addWorksheet(wb, "Anomalies_Roll5")
writeData(wb, "Anomalies_Roll5", annual_anomalies, headerStyle = hdr)
setColWidths(wb, "Anomalies_Roll5", cols = 1:ncol(annual_anomalies), widths = "auto")

for (prov in sort(unique(annual_df$province_en))) {
  sub_p <- annual_df %>% filter(province_en == prov) %>% arrange(year)
  addWorksheet(wb, prov)
  writeData(wb, prov, sub_p, headerStyle = hdr)
  setColWidths(wb, prov, cols = 1:ncol(sub_p), widths = "auto")
}

excel_out <- file.path(stage5_dir, "Stage5_Annual_Variability_1981_2025.xlsx")
saveWorkbook(wb, excel_out, overwrite = TRUE)

# ---------------------------------------------------------
# 3. Makale tarz?? ??ngilizce grafik temas??
# ---------------------------------------------------------
theme_journal <- function(base_size = 10.5) {
  theme_classic(base_size = base_size) +
    theme(
      panel.grid.major.y = element_line(color = "#E5E7EB", linewidth = 0.4),
      panel.grid.minor   = element_blank(),
      strip.background   = element_rect(fill = "#F8FAFC", color = "#334155", linewidth = 0.6),
      strip.text         = element_text(face = "bold", size = 9.5, color = "#0F172A"),
      plot.title         = element_text(face = "bold", size = 12.5, color = "#0F172A"),
      plot.subtitle      = element_text(size = 9.5, color = "#475569"),
      plot.caption       = element_text(size = 8, color = "#64748B", hjust = 0),
      axis.title         = element_text(face = "bold", size = 10, color = "#0F172A"),
      legend.position    = "top",
      legend.title       = element_text(face = "bold", size = 9),
      plot.margin        = margin(10, 12, 10, 10)
    )
}

index_labels <- c(
  PRCPTOT = "Annual Total Precipitation (mm)",
  R1mm    = "Wet Days, RR >= 1 mm (days/yr)",
  R10mm   = "Heavy Days, RR >= 10 mm (days/yr)",
  R20mm   = "Very Heavy Days, RR >= 20 mm (days/yr)",
  SDII    = "Daily Intensity, SDII (mm/day)",
  RX1day  = "Max 1-Day Precipitation (mm)",
  RX5day  = "Max 5-Day Precipitation (mm)",
  CDD     = "Max Consecutive Dry Days (days)",
  CWD     = "Max Consecutive Wet Days (days)"
)

# ---------------------------------------------------------
# 4. Her il i??in ayr?? ??ok panelli zaman serisi (1981-2025)
# ---------------------------------------------------------
plot_indices <- intersect(c("PRCPTOT", "R1mm", "R10mm", "SDII", "RX1day", "CDD", "CWD"), present_indices)

for (prov in sort(unique(annual_df$province_en))) {
  sub_long <- annual_anomalies %>%
    filter(province_en == prov, index %in% plot_indices) %>%
    mutate(index_lbl = factor(index, levels = plot_indices, labels = index_labels[plot_indices]))
  
  p_prov <- ggplot(sub_long, aes(x = year)) +
    geom_hline(aes(yintercept = clim_mean), linetype = "dotted", color = "#64748B", linewidth = 0.6) +
    geom_line(aes(y = value), color = "#1E3A5F", linewidth = 0.65) +
    geom_line(aes(y = roll5_mean), color = "#C0392B", linewidth = 0.95) +
    facet_wrap(~index_lbl, scales = "free_y", ncol = 2) +
    scale_x_continuous(breaks = seq(1985, 2025, by = 10)) +
    labs(
      title = paste0("Annual Precipitation Variability ??? ", prov, " (1981???2025)"),
      subtitle = "Blue: annual series | Red: 5-year centered moving average | Dotted grey: 1981???2025 mean",
      x = "Year",
      y = NULL,
      caption = "Source: NASA POWER (PRECTOTCORR). Missing/incomplete years are masked as NA."
    ) +
    theme_journal(base_size = 10)
  
  ggsave(
    filename = file.path(fig_prov_dir, paste0("Fig_TS_", prov, "_EN.png")),
    plot = p_prov,
    width = 11,
    height = 9.5,
    dpi = 300
  )
}

# ---------------------------------------------------------
# 5. ??l bazl?? kar????la??t??rmal?? grafikler
# ---------------------------------------------------------
# 5a. ??ndeks bazl?? 9 il anomali ??ubuk/??izgi paneli
for (idx in plot_indices) {
  sub_idx <- annual_anomalies %>%
    filter(index == idx) %>%
    mutate(anom_sign = if_else(anomaly >= 0, "Positive", "Negative"))
  
  p_anom <- ggplot(sub_idx, aes(x = year, y = anomaly)) +
    geom_col(aes(fill = anom_sign), width = 0.72, show.legend = FALSE) +
    geom_line(aes(y = roll5_mean - clim_mean), color = "#0F172A", linewidth = 0.75) +
    scale_fill_manual(values = c("Positive" = "#1F618D", "Negative" = "#C0392B")) +
    facet_wrap(~province_en, scales = "free_y", ncol = 3) +
    scale_x_continuous(breaks = seq(1985, 2025, by = 10)) +
    labs(
      title = paste0("Interannual Anomalies of ", idx, " Across Nine Provinces (1981???2025)"),
      subtitle = "Bars: departure from 1981???2025 mean | Black line: 5-year smoothed anomaly",
      x = "Year",
      y = paste0(idx, " anomaly"),
      caption = "Source: NASA POWER (PRECTOTCORR), Southeastern Anatolia, Turkey."
    ) +
    theme_journal()
  
  ggsave(
    filename = file.path(fig_comp_dir, paste0("Comp_Anomaly_", idx, "_EN.png")),
    plot = p_anom,
    width = 12,
    height = 8.2,
    dpi = 300
  )
}

# 5b. Varyasyon katsay??s?? (CV %) kar????la??t??rmas??
p_cv <- ggplot(prov_stats %>% filter(index %in% plot_indices),
               aes(x = reorder(province_en, cv_pct), y = cv_pct, fill = province_en)) +
  geom_col(show.legend = FALSE, width = 0.7) +
  coord_flip() +
  facet_wrap(~index, scales = "free_x", ncol = 3) +
  labs(
    title = "Coefficient of Variation (CV, %) by Province and Index",
    subtitle = "Higher CV indicates stronger interannual dispersion (1981???2025)",
    x = NULL,
    y = "CV (%)"
  ) +
  theme_journal()

ggsave(file.path(fig_comp_dir, "Comp_CV_Heatmap_Bars_EN.png"), plot = p_cv, width = 12, height = 8, dpi = 300)

# 5c. Y??ll??k da????l??m (Boxplot + Jitter) kar????la??t??rmas??
box_df <- annual_df %>%
  pivot_longer(cols = all_of(plot_indices), names_to = "index", values_to = "value") %>%
  mutate(index = factor(index, levels = plot_indices))

p_box <- ggplot(box_df, aes(x = reorder(province_en, value, FUN = median, na.rm = TRUE), y = value)) +
  geom_boxplot(outlier.size = 1.1, outlier.alpha = 0.5, fill = "#DCE6F1", color = "#1E3A5F") +
  coord_flip() +
  facet_wrap(~index, scales = "free_x", ncol = 3) +
  labs(
    title = "Distribution of Annual Precipitation Indices Across Provinces (1981???2025)",
    subtitle = "Boxes show IQR and median; whiskers span 1.5x IQR",
    x = NULL,
    y = "Index value"
  ) +
  theme_journal()

ggsave(file.path(fig_comp_dir, "Comp_Boxplot_Provinces_EN.png"), plot = p_box, width = 12, height = 8.2, dpi = 300)

# ---------------------------------------------------------
# 6. Yeni klas??r penceresi + grafik penceresi a??
# ---------------------------------------------------------
open_dir_window <- function(path) {
  p <- normalizePath(path, winslash = "/", mustWork = FALSE)
  if (.Platform$OS.type == "windows") {
    shell.exec(p)
  } else if (Sys.info()[["sysname"]] == "Darwin") {
    system2("open", shQuote(p))
  } else {
    system2("xdg-open", shQuote(p))
  }
}

open_dir_window(stage5_dir)

if (interactive()) {
  dev.new(width = 11.5, height = 7.5)
  print(p_box)
}

message("5. Asama tamamlandi -> ", stage5_dir)