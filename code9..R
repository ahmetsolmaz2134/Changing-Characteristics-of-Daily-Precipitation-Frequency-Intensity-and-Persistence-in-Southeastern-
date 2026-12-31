library(dplyr)
library(readr)
library(tidyr)
library(openxlsx)
library(ggplot2)
library(trend)

# ---------------------------------------------------------
# 1. Yeni ????kt?? klas??r?? (10. A??ama)
# ---------------------------------------------------------
stage10_dir <- file.path(getwd(), "Outputs", "Stage10_Comparative_Evaluation")
fig_dir     <- file.path(stage10_dir, "Figures_EN")
dir.create(stage10_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)

# ---------------------------------------------------------
# 2. ??nceki a??ama girdilerini bul ve y??kle
# ---------------------------------------------------------
find_first_existing <- function(paths) {
  hit <- paths[file.exists(paths)]
  if (length(hit) == 0) return(NA_character_)
  hit[1]
}

annual_path <- find_first_existing(c(
  file.path(getwd(), "Outputs", "Stage4_Precipitation_Indices", "Annual_Precipitation_Indices_1981_2025.csv"),
  file.path(getwd(), "Outputs", "Tables", "Annual_Precipitation_Indices_1981_2025.csv")
))
if (is.na(annual_path)) {
  stop("Annual_Precipitation_Indices_1981_2025.csv bulunamadi. Once 4. Asama ciktisini uretin.")
}

normalize_prov_en <- function(df) {
  if ("province_en" %in% names(df)) return(df)
  df %>%
    mutate(province_en = recode(
      province,
      "Ad??yaman"   = "Adiyaman",
      "Batman"     = "Batman",
      "Diyarbak??r" = "Diyarbakir",
      "Gaziantep"  = "Gaziantep",
      "Kilis"      = "Kilis",
      "Mardin"     = "Mardin",
      "Siirt"      = "Siirt",
      "????rnak"     = "Sirnak",
      "??anl??urfa"  = "Sanliurfa"
    ))
}

annual_df <- read_csv(annual_path, show_col_types = FALSE) %>%
  normalize_prov_en() %>%
  mutate(year = as.integer(year)) %>%
  filter(between(year, 1981L, 2025L)) %>%
  arrange(province_en, year)

target_indices <- c("R1mm", "R10mm", "R20mm", "SDII", "RX1day", "RX5day", "CDD", "CWD", "PRCPTOT")
present_indices <- intersect(target_indices, names(annual_df))

mk_path <- find_first_existing(c(
  file.path(getwd(), "Outputs", "Stage7_Mann_Kendall_Trend", "Stage7_Mann_Kendall_All_Results.csv")
))
sen_path <- find_first_existing(c(
  file.path(getwd(), "Outputs", "Stage8_Sens_Slope_Analysis", "Stage8_Sens_Slope_All_Results.csv")
))

if (!is.na(sen_path)) {
  trend_df <- read_csv(sen_path, show_col_types = FALSE) %>%
    normalize_prov_en() %>%
    filter(index %in% present_indices)
} else {
  trend_df <- annual_df %>%
    pivot_longer(cols = all_of(present_indices), names_to = "index", values_to = "value") %>%
    group_by(province, province_en, index) %>%
    summarise(
      n_valid = sum(!is.na(value)),
      sen_slope = {
        v <- value[!is.na(value)]
        if (length(v) >= 10) as.numeric(trend::sens.slope(v)$estimates) else NA_real_
      },
      mk_p = {
        v <- value[!is.na(value)]
        if (length(v) >= 10) as.numeric(trend::mk.test(v)$p.value) else NA_real_
      },
      mk_sig = !is.na(mk_p) & mk_p < 0.05,
      .groups = "drop"
    )
}

if (!is.na(mk_path)) {
  mk_df <- read_csv(mk_path, show_col_types = FALSE) %>%
    normalize_prov_en() %>%
    select(any_of(c("province_en", "index", "mk_Z", "mk_p", "sig_flag", "trend_dir_en")))
  trend_df <- trend_df %>%
    left_join(mk_df, by = c("province_en", "index"))
}

# Eksik anlaml??l??k s??tunlar??n?? g??venli bi??imde tamamla
if (!"sig_flag" %in% names(trend_df)) trend_df$sig_flag <- NA
if (!"mk_sig"   %in% names(trend_df)) trend_df$mk_sig   <- NA
if (!"mk_p"     %in% names(trend_df)) trend_df$mk_p     <- NA_real_

trend_join_cols <- intersect(
  c("province_en", "index", "sen_slope", "slope_decade", "unit_en", "mk_Z", "mk_p", "mk_sig", "sig_flag", "comment_en"),
  names(trend_df)
)

# ---------------------------------------------------------
# 3. Dokuz il kar????la??t??rma tablosu ve indeks ??zetleri
# ---------------------------------------------------------
prov_comp_long <- annual_df %>%
  pivot_longer(cols = all_of(present_indices), names_to = "index", values_to = "value") %>%
  group_by(province, province_en, index) %>%
  summarise(
    n_valid    = sum(!is.na(value)),
    mean_val   = round(mean(value, na.rm = TRUE), 3),
    sd_val     = round(sd(value, na.rm = TRUE), 3),
    cv_pct     = round(if_else(mean(value, na.rm = TRUE) != 0, 100 * sd(value, na.rm = TRUE) / abs(mean(value, na.rm = TRUE)), NA_real_), 2),
    median_val = round(median(value, na.rm = TRUE), 3),
    min_val    = round(suppressWarnings(min(value, na.rm = TRUE)), 3),
    max_val    = round(suppressWarnings(max(value, na.rm = TRUE)), 3),
    .groups = "drop"
  ) %>%
  left_join(
    trend_df %>% select(all_of(trend_join_cols)) %>% distinct(province_en, index, .keep_all = TRUE),
    by = c("province_en", "index")
  ) %>%
  mutate(
    sig_flag_l = suppressWarnings(as.logical(if ("sig_flag" %in% names(.)) sig_flag else NA)),
    mk_sig_l   = suppressWarnings(as.logical(if ("mk_sig"   %in% names(.)) mk_sig   else NA)),
    mk_p_n     = suppressWarnings(as.numeric(if ("mk_p"     %in% names(.)) mk_p     else NA_real_)),
    sig_any    = coalesce(sig_flag_l, mk_sig_l, !is.na(mk_p_n) & mk_p_n < 0.05, FALSE),
    trend_dir_comp = case_when(
      is.na(sen_slope) ~ "Insufficient",
      sen_slope > 0    ~ "Increasing",
      sen_slope < 0    ~ "Decreasing",
      TRUE             ~ "No change"
    ),
    index = factor(index, levels = target_indices)
  ) %>%
  select(-sig_flag_l, -mk_sig_l, -mk_p_n) %>%
  arrange(province_en, index)

prov_comp_wide_mean <- prov_comp_long %>%
  select(province, province_en, index, mean_val) %>%
  pivot_wider(names_from = index, values_from = mean_val)

prov_comp_wide_slope <- prov_comp_long %>%
  select(province, province_en, index, sen_slope) %>%
  pivot_wider(names_from = index, values_from = sen_slope, names_prefix = "slope_")

index_stats_summary <- prov_comp_long %>%
  group_by(index) %>%
  summarise(
    reg_mean_of_means = round(mean(mean_val, na.rm = TRUE), 3),
    reg_sd_of_means   = round(sd(mean_val, na.rm = TRUE), 3),
    lowest_prov       = province_en[which.min(mean_val)],
    lowest_mean       = min(mean_val, na.rm = TRUE),
    highest_prov      = province_en[which.max(mean_val)],
    highest_mean      = max(mean_val, na.rm = TRUE),
    mean_cv_pct       = round(mean(cv_pct, na.rm = TRUE), 2),
    median_sen_slope  = round(median(sen_slope, na.rm = TRUE), 4),
    min_sen_slope     = round(min(sen_slope, na.rm = TRUE), 4),
    max_sen_slope     = round(max(sen_slope, na.rm = TRUE), 4),
    n_inc_provinces   = sum(sen_slope > 0, na.rm = TRUE),
    n_dec_provinces   = sum(sen_slope < 0, na.rm = TRUE),
    n_sig_trends      = sum(sig_any, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  arrange(index)

# ---------------------------------------------------------
# 4. CSV ve ??ok Sayfal?? Excel ????kt??lar??
# ---------------------------------------------------------
write_csv(prov_comp_long,       file.path(stage10_dir, "Stage10_Nine_Provinces_Comparison_Long.csv"))
write_csv(prov_comp_wide_mean,  file.path(stage10_dir, "Stage10_Nine_Provinces_Means_Wide.csv"))
write_csv(prov_comp_wide_slope, file.path(stage10_dir, "Stage10_Nine_Provinces_Slopes_Wide.csv"))
write_csv(index_stats_summary,  file.path(stage10_dir, "Stage10_Index_Statistical_Summaries.csv"))

wb <- createWorkbook()
hdr <- createStyle(textDecoration = "bold", fgFill = "#16324F", fontColour = "#FFFFFF", halign = "center")

sheets <- list(
  Index_Summaries = index_stats_summary,
  Means_Wide      = prov_comp_wide_mean,
  Slopes_Wide     = prov_comp_wide_slope,
  Comparison_Long = prov_comp_long
)

for (nm in names(sheets)) {
  addWorksheet(wb, nm)
  writeData(wb, nm, sheets[[nm]], headerStyle = hdr)
  setColWidths(wb, nm, cols = 1:ncol(sheets[[nm]]), widths = "auto")
}

excel_out <- file.path(stage10_dir, "Stage10_Nine_Provinces_Comparative_Evaluation.xlsx")
saveWorkbook(wb, excel_out, overwrite = TRUE)

# ---------------------------------------------------------
# 5. ??ngilizce, Makale Kalitesinde Grafikler (300 DPI)
# ---------------------------------------------------------
theme_journal <- function(base_size = 10.5) {
  theme_classic(base_size = base_size) +
    theme(
      panel.grid.major.x = element_line(color = "#E5E7EB", linewidth = 0.4),
      panel.grid.minor   = element_blank(),
      strip.background   = element_rect(fill = "#F8FAFC", color = "#334155", linewidth = 0.6),
      strip.text         = element_text(face = "bold", size = 9.2, color = "#0F172A"),
      plot.title         = element_text(face = "bold", size = 12.5, color = "#0F172A"),
      plot.subtitle      = element_text(size = 9.5, color = "#475569"),
      plot.caption       = element_text(size = 8, color = "#64748B", hjust = 0),
      axis.title         = element_text(face = "bold", size = 10, color = "#0F172A"),
      legend.position    = "top",
      legend.title       = element_text(face = "bold", size = 9)
    )
}

p_slope_comp <- ggplot(prov_comp_long, aes(x = reorder(province_en, sen_slope), y = sen_slope, fill = trend_dir_comp)) +
  geom_col(aes(alpha = sig_any), width = 0.72, color = "#1E293B", linewidth = 0.25) +
  geom_hline(yintercept = 0, color = "#0F172A", linewidth = 0.55) +
  coord_flip() +
  scale_fill_manual(
    values = c("Increasing" = "#1B4F72", "Decreasing" = "#B03A2E", "No change" = "#64748B", "Insufficient" = "#CBD5E1"),
    name = "Trend Direction"
  ) +
  scale_alpha_manual(
    values = c("TRUE" = 1.0, "FALSE" = 0.45),
    labels = c("TRUE" = "Significant (p < 0.05)", "FALSE" = "Non-significant"),
    name = "Statistical Significance"
  ) +
  facet_wrap(~index, scales = "free_x", ncol = 3) +
  labs(
    title = "Cross-Province Comparison of Sen's Slope Magnitudes (1981???2025)",
    subtitle = "Solid bars denote statistically significant trends; shaded bars denote non-significant tendencies",
    x = NULL,
    y = "Sen's Slope (native units/year)",
    caption = "Source: NASA POWER (PRECTOTCORR), Southeastern T??rkiye (9 provinces)."
  ) +
  theme_journal()

ggsave(file.path(fig_dir, "Fig10_Sens_Slope_Comparison_EN.png"), plot = p_slope_comp, width = 12.6, height = 8.4, dpi = 300)

z_prof <- prov_comp_long %>%
  group_by(index) %>%
  mutate(z_mean = as.numeric(scale(mean_val))) %>%
  ungroup()

p_zprof <- ggplot(z_prof, aes(x = index, y = province_en, fill = z_mean)) +
  geom_tile(color = "white", linewidth = 0.7) +
  geom_text(aes(label = sprintf("%.1f", mean_val)), size = 3.0, fontface = "bold", color = "#0F172A") +
  scale_fill_gradient2(low = "#D9822B", mid = "#F8FAFC", high = "#1B4F72", midpoint = 0, name = "Z-score") +
  labs(
    title = "Regional Hydroclimatic Profile Across Nine Provinces (1981???2025)",
    subtitle = "Values show 1981???2025 means; colors show standardized cross-province gradients",
    x = "Precipitation Index",
    y = "Province"
  ) +
  theme_journal() +
  theme(panel.grid = element_blank())

ggsave(file.path(fig_dir, "Fig10_Regional_Profile_Heatmap_EN.png"), plot = p_zprof, width = 11.2, height = 6.2, dpi = 300)

# ---------------------------------------------------------
# 6. Yeni klas??r penceresi + grafik penceresi a??
# ---------------------------------------------------------
open_dir_window <- function(path) {
  p <- tryCatch(normalizePath(path, winslash = "/", mustWork = FALSE), error = function(e) path)
  tryCatch({
    if (.Platform$OS.type == "windows") {
      shell.exec(p)
    } else if (Sys.info()[["sysname"]] == "Darwin") {
      system2("open", shQuote(p))
    } else {
      system2("xdg-open", shQuote(p))
    }
  }, error = function(e) invisible(NULL))
}

open_dir_window(stage10_dir)

if (interactive()) {
  tryCatch({
    dev.new(width = 12, height = 8)
    print(p_slope_comp)
  }, error = function(e) invisible(NULL))
}

message("10. Asama tamamlandi -> ", stage10_dir)