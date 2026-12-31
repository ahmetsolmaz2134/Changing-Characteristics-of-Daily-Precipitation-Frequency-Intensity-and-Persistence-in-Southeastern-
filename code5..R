library(dplyr)
library(readr)
library(tidyr)
library(lubridate)
library(zoo)
library(openxlsx)
library(ggplot2)

# ---------------------------------------------------------
# 1. Yeni ????kt?? klas??r?? (6. A??ama)
# ---------------------------------------------------------
stage6_dir   <- file.path(getwd(), "Outputs", "Stage6_Seasonal_Analysis")
fig_seas_dir <- file.path(stage6_dir, "Figures_EN", "Seasonal_Series")
fig_comp_dir <- file.path(stage6_dir, "Figures_EN", "Comparisons")

dir.create(stage6_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(fig_seas_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(fig_comp_dir, recursive = TRUE, showWarnings = FALSE)

# Temizlenmi?? g??nl??k veriyi oku
clean_candidates <- c(
  file.path(getwd(), "Data", "Clean", "All_Provinces_Clean_Daily.csv"),
  file.path(getwd(), "Outputs", "Stage3_QC_Clean", "All_Provinces_Clean_Daily.csv")
)
clean_path <- clean_candidates[file.exists(clean_candidates)][1]
if (is.na(clean_path)) {
  stop("All_Provinces_Clean_Daily.csv bulunamadi. Once 3. Asama temiz verisini uretin.")
}

clean_df <- read_csv(clean_path, show_col_types = FALSE) %>%
  mutate(
    date = as.Date(date),
    year = year(date),
    month = month(date),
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
    },
    season_tr = case_when(
      month %in% c(12, 1, 2) ~ "K????",
      month %in% c(3, 4, 5)  ~ "??lkbahar",
      month %in% c(6, 7, 8)  ~ "Yaz",
      TRUE                   ~ "Sonbahar"
    ),
    season_en = factor(
      case_when(
        month %in% c(12, 1, 2) ~ "Winter",
        month %in% c(3, 4, 5)  ~ "Spring",
        month %in% c(6, 7, 8)  ~ "Summer",
        TRUE                   ~ "Autumn"
      ),
      levels = c("Winter", "Spring", "Summer", "Autumn")
    ),
    # Aral??k bir sonraki y??l??n k???? d??nemine atan??r
    season_year = if_else(month == 12L, year + 1L, year)
  ) %>%
  filter(between(season_year, 1981L, 2025L))

# ---------------------------------------------------------
# 2. Mevsimsel ard??????k kurak/ya??????l?? d??nem (CDD / CWD) yard??mc??s??
# ---------------------------------------------------------
max_spell_na_safe <- function(rr, cond_fun) {
  if (all(is.na(rr))) return(NA_real_)
  flag <- ifelse(is.na(rr), NA_integer_, ifelse(cond_fun(rr), 1L, 0L))
  rle_x <- rle(flag)
  idx <- which(!is.na(rle_x$values) & rle_x$values == 1L)
  if (length(idx) == 0) return(0)
  max(rle_x$lengths[idx])
}

min_completeness <- 0.85

seasonal_indices <- clean_df %>%
  arrange(province_en, season_year, season_en, date) %>%
  group_by(province_en, season_year, season_en) %>%
  mutate(rx5_day = zoo::rollsum(PRECTOTCORR_qc, k = 5, fill = NA_real_, align = "right")) %>%
  ungroup() %>%
  group_by(province, province_en, season_year, season_tr, season_en) %>%
  summarise(
    total_days   = n(),
    valid_days   = sum(!is.na(PRECTOTCORR_qc)),
    completeness = valid_days / total_days,
    PRCPTOT      = if_else(completeness >= min_completeness, sum(PRECTOTCORR_qc, na.rm = TRUE), NA_real_),
    R1mm         = if_else(completeness >= min_completeness, sum(PRECTOTCORR_qc >= 1.0, na.rm = TRUE), NA_real_),
    R10mm        = if_else(completeness >= min_completeness, sum(PRECTOTCORR_qc >= 10.0, na.rm = TRUE), NA_real_),
    R20mm        = if_else(completeness >= min_completeness, sum(PRECTOTCORR_qc >= 20.0, na.rm = TRUE), NA_real_),
    RX1day       = if_else(completeness >= min_completeness, max(PRECTOTCORR_qc, na.rm = TRUE), NA_real_),
    RX5day       = if_else(completeness >= min_completeness, max(rx5_day, na.rm = TRUE), NA_real_),
    CDD          = if_else(completeness >= min_completeness, max_spell_na_safe(PRECTOTCORR_qc, function(x) x < 1.0), NA_real_),
    CWD          = if_else(completeness >= min_completeness, max_spell_na_safe(PRECTOTCORR_qc, function(x) x >= 1.0), NA_real_),
    .groups = "drop"
  ) %>%
  mutate(
    SDII = if_else(!is.na(R1mm) & R1mm > 0, PRCPTOT / R1mm, NA_real_),
    completeness_pct = round(100 * completeness, 2)
  ) %>%
  arrange(province_en, season_year, season_en)

# ---------------------------------------------------------
# 3. Mevsimsel kar????la??t??rma tablolar??
# ---------------------------------------------------------
seas_indices <- c("PRCPTOT", "R1mm", "R10mm", "R20mm", "SDII", "RX1day", "RX5day", "CDD", "CWD")

prov_season_summary <- seasonal_indices %>%
  pivot_longer(cols = all_of(seas_indices), names_to = "index", values_to = "value") %>%
  group_by(province, province_en, season_en, season_tr, index) %>%
  summarise(
    n_valid    = sum(!is.na(value)),
    mean_val   = mean(value, na.rm = TRUE),
    sd_val     = sd(value, na.rm = TRUE),
    cv_pct     = if_else(mean_val != 0, 100 * sd_val / abs(mean_val), NA_real_),
    median_val = median(value, na.rm = TRUE),
    max_val    = suppressWarnings(max(value, na.rm = TRUE)),
    .groups = "drop"
  ) %>%
  mutate(index = factor(index, levels = seas_indices)) %>%
  arrange(province_en, season_en, index)

regional_season_summary <- seasonal_indices %>%
  pivot_longer(cols = all_of(seas_indices), names_to = "index", values_to = "value") %>%
  group_by(season_en, season_tr, index) %>%
  summarise(
    reg_mean = mean(value, na.rm = TRUE),
    reg_sd   = sd(value, na.rm = TRUE),
    reg_min  = suppressWarnings(min(value, na.rm = TRUE)),
    reg_max  = suppressWarnings(max(value, na.rm = TRUE)),
    .groups = "drop"
  ) %>%
  mutate(index = factor(index, levels = seas_indices)) %>%
  arrange(season_en, index)

# Mevsimsel ya????????n y??ll??k toplam i??indeki pay?? (%)
season_share_tbl <- seasonal_indices %>%
  group_by(province_en, season_year) %>%
  mutate(annual_sum = sum(PRCPTOT, na.rm = TRUE)) %>%
  ungroup() %>%
  group_by(province, province_en, season_en, season_tr) %>%
  summarise(
    mean_PRCPTOT = mean(PRCPTOT, na.rm = TRUE),
    share_pct    = mean(if_else(annual_sum > 0, 100 * PRCPTOT / annual_sum, NA_real_), na.rm = TRUE),
    .groups = "drop"
  )

write_csv(seasonal_indices,        file.path(stage6_dir, "Stage6_Seasonal_Indices_1981_2025.csv"))
write_csv(prov_season_summary,     file.path(stage6_dir, "Stage6_Province_Season_Summary.csv"))
write_csv(regional_season_summary,  file.path(stage6_dir, "Stage6_Regional_Season_Summary.csv"))
write_csv(season_share_tbl,        file.path(stage6_dir, "Stage6_Seasonal_Precipitation_Share.csv"))

# ??ok sayfal?? Excel ????kt??s??
wb <- createWorkbook()
hdr <- createStyle(textDecoration = "bold", fgFill = "#16324F", fontColour = "#FFFFFF", halign = "center")

addWorksheet(wb, "Regional_Season_Summary")
writeData(wb, "Regional_Season_Summary", regional_season_summary, headerStyle = hdr)
setColWidths(wb, "Regional_Season_Summary", cols = 1:ncol(regional_season_summary), widths = "auto")

addWorksheet(wb, "Province_Season_Summary")
writeData(wb, "Province_Season_Summary", prov_season_summary, headerStyle = hdr)
setColWidths(wb, "Province_Season_Summary", cols = 1:ncol(prov_season_summary), widths = "auto")

addWorksheet(wb, "Seasonal_Share_Pct")
writeData(wb, "Seasonal_Share_Pct", season_share_tbl, headerStyle = hdr)
setColWidths(wb, "Seasonal_Share_Pct", cols = 1:ncol(season_share_tbl), widths = "auto")

for (s_name in c("Winter", "Spring", "Summer", "Autumn")) {
  sub_s <- seasonal_indices %>% filter(season_en == s_name)
  addWorksheet(wb, s_name)
  writeData(wb, s_name, sub_s, headerStyle = hdr)
  setColWidths(wb, s_name, cols = 1:ncol(sub_s), widths = "auto")
}

excel_out <- file.path(stage6_dir, "Stage6_Seasonal_Analysis_1981_2025.xlsx")
saveWorkbook(wb, excel_out, overwrite = TRUE)

# ---------------------------------------------------------
# 4. Makale tarz?? ??ngilizce grafikler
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

season_cols <- c(
  "Winter" = "#1B4F72",
  "Spring" = "#1E8449",
  "Summer" = "#D68910",
  "Autumn" = "#9A2A2A"
)

# 4a. Mevsimsel zaman serisi panelleri (9 il x 4 mevsim)
plot_idx_list <- c("PRCPTOT", "R1mm", "R10mm", "R20mm", "SDII", "RX1day", "CDD", "CWD")
for (idx in plot_idx_list) {
  p_ts <- ggplot(seasonal_indices, aes(x = season_year, y = .data[[idx]], color = season_en)) +
    geom_line(linewidth = 0.65, alpha = 0.9) +
    geom_smooth(method = "lm", se = FALSE, linetype = "dashed", linewidth = 0.55) +
    scale_color_manual(values = season_cols, name = "Season") +
    facet_wrap(~province_en, scales = "free_y", ncol = 3) +
    scale_x_continuous(breaks = seq(1985, 2025, by = 10)) +
    labs(
      title = paste0("Seasonal Evolution of ", idx, " (1981???2025)"),
      subtitle = "December assigned to the following winter year (DJF, MAM, JJA, SON)",
      x = "Season Year",
      y = idx,
      caption = "Source: NASA POWER (PRECTOTCORR), Southeastern Anatolia, Turkey."
    ) +
    theme_journal()
  
  ggsave(file.path(fig_seas_dir, paste0("Seas_TS_", idx, "_EN.png")), p_ts, width = 12, height = 8.4, dpi = 300)
}

# 4b. Mevsimsel ya?????? pay?? ??s?? haritas?? (9 il x 4 mevsim)
p_share <- ggplot(season_share_tbl, aes(x = season_en, y = province_en, fill = share_pct)) +
  geom_tile(color = "white", linewidth = 0.7) +
  geom_text(aes(label = sprintf("%.1f%%", share_pct)), size = 3.4, fontface = "bold", color = "#0F172A") +
  scale_fill_gradient(low = "#FEF9E7", high = "#1B4F72", name = "Share (%)") +
  labs(
    title = "Seasonal Contribution to Total Precipitation (1981???2025)",
    subtitle = "Mean percentage share of PRCPTOT by meteorological season",
    x = "Season",
    y = "Province"
  ) +
  theme_journal() +
  theme(panel.grid = element_blank())

ggsave(file.path(fig_comp_dir, "Comp_Seasonal_Share_Heatmap_EN.png"), p_share, width = 9.5, height = 6, dpi = 300)

# 4c. Mevsimsel da????l??m (Boxplot) kar????la??t??rmas??
box_seas <- seasonal_indices %>%
  pivot_longer(cols = all_of(c("PRCPTOT", "R1mm", "R10mm", "SDII", "RX1day", "CDD")),
               names_to = "index", values_to = "value") %>%
  mutate(index = factor(index, levels = c("PRCPTOT", "R1mm", "R10mm", "SDII", "RX1day", "CDD")))

p_sbox <- ggplot(box_seas, aes(x = season_en, y = value, fill = season_en)) +
  geom_boxplot(outlier.size = 0.9, outlier.alpha = 0.45) +
  scale_fill_manual(values = season_cols, guide = "none") +
  facet_wrap(~index, scales = "free_y", ncol = 3) +
  labs(
    title = "Seasonal Distribution of Precipitation Indices Across Nine Provinces",
    subtitle = "Interannual variability by season (1981???2025)",
    x = "Season",
    y = "Index value"
  ) +
  theme_journal()

ggsave(file.path(fig_comp_dir, "Comp_Seasonal_Boxplot_EN.png"), p_sbox, width = 12, height = 8, dpi = 300)

# ---------------------------------------------------------
# 5. Yeni klas??r penceresi + grafik penceresi a??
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

open_dir_window(stage6_dir)

if (interactive()) {
  dev.new(width = 11, height = 7)
  print(p_share)
}

message("6. Asama tamamlandi -> ", stage6_dir)