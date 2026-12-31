library(dplyr)
library(readr)
library(tidyr)
library(openxlsx)
library(ggplot2)
library(trend)

# ---------------------------------------------------------
# 1. Yeni ????kt?? klas??r?? (8. A??ama)
# ---------------------------------------------------------
stage8_dir <- file.path(getwd(), "Outputs", "Stage8_Sens_Slope_Analysis")
fig_dir    <- file.path(stage8_dir, "Figures_EN")
dir.create(stage8_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)

# 4. A??ama y??ll??k indeks dosyas??n?? bul
annual_candidates <- c(
  file.path(getwd(), "Outputs", "Stage4_Precipitation_Indices", "Annual_Precipitation_Indices_1981_2025.csv"),
  file.path(getwd(), "Outputs", "Tables", "Annual_Precipitation_Indices_1981_2025.csv")
)
annual_path <- annual_candidates[file.exists(annual_candidates)][1]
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
  filter(between(year, 1981L, 2025L)) %>%
  arrange(province_en, year)

index_meta <- tibble::tribble(
  ~index,    ~unit_tr,       ~unit_en,
  "PRCPTOT", "mm/y??l",       "mm/year",
  "R1mm",    "g??n/y??l",      "days/year",
  "R10mm",   "g??n/y??l",      "days/year",
  "R20mm",   "g??n/y??l",      "days/year",
  "SDII",    "mm/g??n/y??l",   "mm/day/year",
  "RX1day",  "mm/y??l",       "mm/year",
  "RX5day",  "mm/y??l",       "mm/year",
  "CDD",     "g??n/y??l",      "days/year",
  "CWD",     "g??n/y??l",      "days/year"
)

index_cols <- intersect(index_meta$index, names(annual_df))

# ---------------------------------------------------------
# 2. Sen's Slope + %95 G??ven Aral?????? + MK Anlaml??l??k
# ---------------------------------------------------------
calc_sen_suite <- function(x, alpha = 0.05) {
  v <- as.numeric(x)
  v <- v[!is.na(v)]
  n <- length(v)
  
  if (n < 10 || length(unique(v)) < 3) {
    return(tibble(
      n_valid      = n,
      sen_slope    = NA_real_,
      conf_low_95  = NA_real_,
      conf_high_95 = NA_real_,
      slope_decade = NA_real_,
      mk_p         = NA_real_,
      mk_sig       = FALSE,
      comment_tr   = "Yetersiz veri",
      comment_en   = "Insufficient data"
    ))
  }
  
  sen <- trend::sens.slope(v, conf.level = 1 - alpha)
  mk  <- trend::mk.test(v)
  
  slope_val <- unname(as.numeric(sen$estimates))
  ci_low    <- unname(as.numeric(sen$conf.int[1]))
  ci_high   <- unname(as.numeric(sen$conf.int[2]))
  p_val     <- as.numeric(mk$p.value)
  sig_flag  <- p_val < alpha
  
  c_tr <- dplyr::case_when(
    slope_val > 0 ~ "Art????",
    slope_val < 0 ~ "Azal????",
    TRUE          ~ "De??i??im yok"
  )
  c_en <- dplyr::case_when(
    slope_val > 0 ~ "Increasing",
    slope_val < 0 ~ "Decreasing",
    TRUE          ~ "No change"
  )
  
  tibble(
    n_valid      = n,
    sen_slope    = round(slope_val, 4),
    conf_low_95  = round(ci_low, 4),
    conf_high_95 = round(ci_high, 4),
    slope_decade = round(slope_val * 10, 3),
    mk_p         = round(p_val, 5),
    mk_sig       = sig_flag,
    comment_tr   = c_tr,
    comment_en   = c_en
  )
}

sen_results <- annual_df %>%
  pivot_longer(cols = all_of(index_cols), names_to = "index", values_to = "value") %>%
  group_by(province, province_en, index) %>%
  summarise(res = list(calc_sen_suite(value, alpha = 0.05)), .groups = "drop") %>%
  unnest(res) %>%
  left_join(index_meta, by = "index") %>%
  mutate(
    index = factor(index, levels = index_meta$index),
    slope_with_unit_en = sprintf("%+.3f %s", sen_slope, unit_en),
    slope_with_unit_tr = sprintf("%+.3f %s", sen_slope, unit_tr)
  ) %>%
  arrange(province_en, index)

# ??ndeks bazl?? ??zet (en y??ksek / en d??????k e??im ve ortanca)
sen_index_summary <- sen_results %>%
  group_by(index, unit_en) %>%
  summarise(
    mean_slope   = round(mean(sen_slope, na.rm = TRUE), 4),
    median_slope = round(median(sen_slope, na.rm = TRUE), 4),
    min_slope    = round(min(sen_slope, na.rm = TRUE), 4),
    min_province = province_en[which.min(sen_slope)],
    max_slope    = round(max(sen_slope, na.rm = TRUE), 4),
    max_province = province_en[which.max(sen_slope)],
    n_sig_pos    = sum(mk_sig & sen_slope > 0, na.rm = TRUE),
    n_sig_neg    = sum(mk_sig & sen_slope < 0, na.rm = TRUE),
    .groups = "drop"
  )

# ---------------------------------------------------------
# 3. CSV ve ??ok Sayfal?? Excel ????kt??lar??
# ---------------------------------------------------------
write_csv(sen_results,       file.path(stage8_dir, "Stage8_Sens_Slope_All_Results.csv"))
write_csv(sen_index_summary, file.path(stage8_dir, "Stage8_Sens_Slope_Index_Summary.csv"))

wb <- createWorkbook()
hdr <- createStyle(textDecoration = "bold", fgFill = "#16324F", fontColour = "#FFFFFF", halign = "center")

addWorksheet(wb, "All_Sens_Slope")
writeData(wb, "All_Sens_Slope", sen_results, headerStyle = hdr)
setColWidths(wb, "All_Sens_Slope", cols = 1:ncol(sen_results), widths = "auto")

addWorksheet(wb, "Significant_p05")
sig_tbl <- sen_results %>% filter(mk_sig)
writeData(wb, "Significant_p05", sig_tbl, headerStyle = hdr)
setColWidths(wb, "Significant_p05", cols = 1:ncol(sig_tbl), widths = "auto")

addWorksheet(wb, "Index_Summary")
writeData(wb, "Index_Summary", sen_index_summary, headerStyle = hdr)
setColWidths(wb, "Index_Summary", cols = 1:ncol(sen_index_summary), widths = "auto")

excel_out <- file.path(stage8_dir, "Stage8_Sens_Slope_Results_1981_2025.xlsx")
saveWorkbook(wb, excel_out, overwrite = TRUE)

# ---------------------------------------------------------
# 4. ??ngilizce, makale kalitesinde grafikler (300 DPI)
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

# 4a. Sen's slope ve %95 g??ven aral?????? (Forest-style plot)
p_forest <- ggplot(sen_results, aes(x = sen_slope, y = province_en, color = mk_sig)) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "#64748B", linewidth = 0.6) +
  geom_errorbarh(aes(xmin = conf_low_95, xmax = conf_high_95), height = 0.25, linewidth = 0.55) +
  geom_point(size = 2.2) +
  scale_color_manual(
    values = c("TRUE" = "#B03A2E", "FALSE" = "#1B4F72"),
    labels = c("TRUE" = "Significant (p < 0.05)", "FALSE" = "Non-significant"),
    name = "Mann???Kendall"
  ) +
  facet_wrap(~index, scales = "free_x", ncol = 3) +
  labs(
    title = "Sen's Slope Estimates with 95% Confidence Intervals (1981???2025)",
    subtitle = "Annual rate of change across nine provinces in Southeastern T??rkiye",
    x = "Sen's Slope (units/year)",
    y = NULL,
    caption = "Units: PRCPTOT/RX1day/RX5day (mm/yr); R1mm/R10mm/R20mm/CDD/CWD (days/yr); SDII (mm/day/yr)."
  ) +
  theme_journal()

ggsave(file.path(fig_dir, "Fig_Sens_Slope_Forest_CI_EN.png"), plot = p_forest, width = 12.5, height = 8.6, dpi = 300)

# 4b. ??ubuk kar????la??t??rma grafi??i (y??ne ve anlaml??l????a g??re)
p_bars <- ggplot(sen_results, aes(x = reorder(province_en, sen_slope), y = sen_slope, fill = mk_sig)) +
  geom_col(width = 0.72) +
  geom_hline(yintercept = 0, color = "#0F172A", linewidth = 0.5) +
  coord_flip() +
  scale_fill_manual(
    values = c("TRUE" = "#B03A2E", "FALSE" = "#94A3B8"),
    labels = c("TRUE" = "p < 0.05", "FALSE" = "p >= 0.05"),
    name = "Significance"
  ) +
  facet_wrap(~index, scales = "free_x", ncol = 3) +
  labs(
    title = "Comparative Magnitude of Sen's Slope Across Nine Provinces",
    subtitle = "Annual trend magnitude by ETCCDI precipitation index (1981???2025)",
    x = NULL,
    y = "Sen's Slope (units/year)"
  ) +
  theme_journal()

ggsave(file.path(fig_dir, "Fig_Sens_Slope_Bars_EN.png"), plot = p_bars, width = 12, height = 8.2, dpi = 300)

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

open_dir_window(stage8_dir)

if (interactive()) {
  dev.new(width = 12, height = 8)
  print(p_forest)
}

message("8. Asama tamamlandi -> ", stage8_dir)