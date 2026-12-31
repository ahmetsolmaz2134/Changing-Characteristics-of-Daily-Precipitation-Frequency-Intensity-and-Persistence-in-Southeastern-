library(dplyr)
library(readr)
library(tidyr)
library(openxlsx)
library(ggplot2)
library(trend)

# Opsiyonel ama otokorelasyon duyarl??l??k analizi i??in ??nerilen paket
has_modmk <- requireNamespace("modifiedmk", quietly = TRUE)

# ---------------------------------------------------------
# 1. Yeni ????kt?? klas??r?? (7. A??ama)
# ---------------------------------------------------------
stage7_dir <- file.path(getwd(), "Outputs", "Stage7_Mann_Kendall_Trend")
fig_dir    <- file.path(stage7_dir, "Figures_EN")
dir.create(stage7_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)

# 4. A??ama y??ll??k indeks dosyas??n?? bul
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
  filter(between(year, 1981L, 2025L)) %>%
  arrange(province_en, year)

index_cols <- intersect(
  c("PRCPTOT", "R1mm", "R10mm", "R20mm", "SDII", "RX1day", "RX5day", "CDD", "CWD"),
  names(annual_df)
)

# ---------------------------------------------------------
# 2. Mann-Kendall + Otokorelasyon + Hamed-Rao Duyarl??l??k Fonksiyonu
# ---------------------------------------------------------
run_mk_suite <- function(x, alpha = 0.05) {
  v <- as.numeric(x)
  v <- v[!is.na(v)]
  n <- length(v)
  
  if (n < 10 || length(unique(v)) < 3) {
    return(tibble(
      n_valid          = n,
      mk_S             = NA_real_,
      mk_Z             = NA_real_,
      mk_tau           = NA_real_,
      mk_p             = NA_real_,
      trend_dir_tr     = "Yetersiz veri",
      trend_dir_en     = "Insufficient data",
      sig_flag         = FALSE,
      sig_label_en     = "Insufficient",
      lag1_acf         = NA_real_,
      acf_crit_95      = NA_real_,
      autocorr_sig     = FALSE,
      mmk_Z_HR         = NA_real_,
      mmk_p_HR         = NA_real_,
      mmk_sig_HR       = NA,
      recommended_test = "None"
    ))
  }
  
  # Klasik Mann-Kendall testi
  mk <- trend::mk.test(v)
  s_val   <- unname(as.numeric(mk$estimates["S"]))
  tau_val <- unname(as.numeric(mk$estimates["tau"]))
  z_val   <- unname(as.numeric(mk$statistic))
  p_val   <- as.numeric(mk$p.value)
  
  dir_tr <- dplyr::case_when(
    z_val > 0 ~ "Artan",
    z_val < 0 ~ "Azalan",
    TRUE      ~ "E??ilimsiz"
  )
  dir_en <- dplyr::case_when(
    z_val > 0 ~ "Increasing",
    z_val < 0 ~ "Decreasing",
    TRUE      ~ "No trend"
  )
  sig_flag <- p_val < alpha
  sig_lbl  <- dplyr::case_when(
    sig_flag & z_val > 0 ~ "Sig. Increasing",
    sig_flag & z_val < 0 ~ "Sig. Decreasing",
    !sig_flag & z_val > 0 ~ "Non-sig. Increasing",
    !sig_flag & z_val < 0 ~ "Non-sig. Decreasing",
    TRUE ~ "No trend"
  )
  
  # Lag-1 seri otokorelasyon kontrol?? (%95 g??ven s??n??r??: +- 1.96 / sqrt(n))
  acf_obj <- suppressWarnings(stats::acf(v, lag.max = 1, plot = FALSE))
  lag1 <- unname(as.numeric(acf_obj$acf[2]))
  crit <- 1.96 / sqrt(n)
  has_ac <- !is.na(lag1) && abs(lag1) > crit
  
  # Otokorelasyona diren??li Hamed-Rao (1998) Modified Mann-Kendall
  mmk_z <- NA_real_
  mmk_p <- NA_real_
  mmk_s <- NA
  if (has_modmk) {
    mmk_res <- tryCatch(modifiedmk::mmkh(v), error = function(e) NULL)
    if (!is.null(mmk_res)) {
      mmk_z <- unname(as.numeric(mmk_res["Corrected Zc"]))
      mmk_p <- unname(as.numeric(mmk_res["new P-value"]))
      mmk_s <- mmk_p < alpha
    }
  }
  
  tibble(
    n_valid          = n,
    mk_S             = s_val,
    mk_Z             = round(z_val, 4),
    mk_tau           = round(tau_val, 4),
    mk_p             = round(p_val, 5),
    trend_dir_tr     = dir_tr,
    trend_dir_en     = dir_en,
    sig_flag         = sig_flag,
    sig_label_en     = sig_lbl,
    lag1_acf         = round(lag1, 4),
    acf_crit_95      = round(crit, 4),
    autocorr_sig     = has_ac,
    mmk_Z_HR         = round(mmk_z, 4),
    mmk_p_HR         = round(mmk_p, 5),
    mmk_sig_HR       = mmk_s,
    recommended_test = if (has_ac && !is.na(mmk_p)) "Modified MK (Hamed-Rao)" else "Classic MK"
  )
}

# ---------------------------------------------------------
# 3. 9 il x 9 indeks i??in ??al????t??r
# ---------------------------------------------------------
mk_results <- annual_df %>%
  pivot_longer(cols = all_of(index_cols), names_to = "index", values_to = "value") %>%
  group_by(province, province_en, index) %>%
  summarise(res = list(run_mk_suite(value, alpha = 0.05)), .groups = "drop") %>%
  unnest(res) %>%
  mutate(index = factor(index, levels = index_cols)) %>%
  arrange(province_en, index)

# Sadece istatistiksel olarak anlaml?? trendler (p < 0.05)
mk_significant <- mk_results %>%
  filter(sig_flag | isTRUE(mmk_sig_HR))

# Otokorelasyon saptanan seriler
mk_autocorr <- mk_results %>%
  filter(autocorr_sig)

# ??ndeks bazl?? ??zet (ka?? ilde anlaml?? art???? / azal???? var)
mk_index_summary <- mk_results %>%
  group_by(index) %>%
  summarise(
    total_provinces   = n(),
    sig_increasing    = sum(sig_flag & mk_Z > 0, na.rm = TRUE),
    sig_decreasing    = sum(sig_flag & mk_Z < 0, na.rm = TRUE),
    non_sig           = sum(!sig_flag, na.rm = TRUE),
    autocorr_flagged  = sum(autocorr_sig, na.rm = TRUE),
    .groups = "drop"
  )

# ---------------------------------------------------------
# 4. CSV ve ??ok Sayfal?? Excel ????kt??lar??
# ---------------------------------------------------------
write_csv(mk_results,       file.path(stage7_dir, "Stage7_Mann_Kendall_All_Results.csv"))
write_csv(mk_significant,   file.path(stage7_dir, "Stage7_Mann_Kendall_Significant.csv"))
write_csv(mk_autocorr,      file.path(stage7_dir, "Stage7_Autocorrelation_Flagged.csv"))
write_csv(mk_index_summary, file.path(stage7_dir, "Stage7_Index_Trend_Summary.csv"))

wb <- createWorkbook()
hdr <- createStyle(textDecoration = "bold", fgFill = "#16324F", fontColour = "#FFFFFF", halign = "center")

addWorksheet(wb, "All_MK_Results")
writeData(wb, "All_MK_Results", mk_results, headerStyle = hdr)
setColWidths(wb, "All_MK_Results", cols = 1:ncol(mk_results), widths = "auto")

addWorksheet(wb, "Significant_p05")
writeData(wb, "Significant_p05", mk_significant, headerStyle = hdr)
setColWidths(wb, "Significant_p05", cols = 1:ncol(mk_significant), widths = "auto")

addWorksheet(wb, "Autocorr_Sensitivity")
writeData(wb, "Autocorr_Sensitivity", mk_autocorr, headerStyle = hdr)
setColWidths(wb, "Autocorr_Sensitivity", cols = 1:ncol(mk_autocorr), widths = "auto")

addWorksheet(wb, "Index_Summary")
writeData(wb, "Index_Summary", mk_index_summary, headerStyle = hdr)
setColWidths(wb, "Index_Summary", cols = 1:ncol(mk_index_summary), widths = "auto")

excel_out <- file.path(stage7_dir, "Stage7_Mann_Kendall_Results_1981_2025.xlsx")
saveWorkbook(wb, excel_out, overwrite = TRUE)

# ---------------------------------------------------------
# 5. ??ngilizce, makale kalitesinde grafikler (300 DPI)
# ---------------------------------------------------------
theme_journal <- function(base_size = 10.5) {
  theme_classic(base_size = base_size) +
    theme(
      panel.grid.major = element_blank(),
      panel.grid.minor = element_blank(),
      plot.title       = element_text(face = "bold", size = 12.5, color = "#0F172A"),
      plot.subtitle    = element_text(size = 9.5, color = "#475569"),
      plot.caption     = element_text(size = 8, color = "#64748B", hjust = 0),
      axis.title       = element_text(face = "bold", size = 10, color = "#0F172A"),
      legend.position  = "right",
      legend.title     = element_text(face = "bold", size = 9)
    )
}

# 5a. Mann-Kendall Z-skoru ??s?? haritas?? (anlaml?? olanlarda y??ld??z * i??aretli)
mk_plot_df <- mk_results %>%
  mutate(cell_label = if_else(sig_flag, sprintf("%.2f*", mk_Z), sprintf("%.2f", mk_Z)))

p_heat <- ggplot(mk_plot_df, aes(x = index, y = province_en, fill = mk_Z)) +
  geom_tile(color = "white", linewidth = 0.7) +
  geom_text(aes(label = cell_label), size = 3.2, fontface = "bold", color = "#0F172A") +
  scale_fill_gradient2(low = "#B03A2E", mid = "#F8FAFC", high = "#1B4F72", midpoint = 0, name = "MK Z-score") +
  labs(
    title = "Mann???Kendall Trend Test Z-Scores (1981???2025)",
    subtitle = "Asterisk (*) denotes statistically significant trends at alpha = 0.05",
    x = "Precipitation Index",
    y = "Province",
    caption = "Positive Z: increasing trend; Negative Z: decreasing trend. Source: NASA POWER (PRECTOTCORR)."
  ) +
  theme_journal()

ggsave(file.path(fig_dir, "Fig_MK_ZScore_Heatmap_EN.png"), plot = p_heat, width = 10.5, height = 6.2, dpi = 300)

# 5b. ??ndeks bazl?? anlaml?? art????/azal???? say??lar??
sum_long <- mk_index_summary %>%
  select(index, sig_increasing, sig_decreasing, non_sig) %>%
  pivot_longer(-index, names_to = "category", values_to = "count") %>%
  mutate(
    category = recode(
      category,
      "sig_increasing" = "Sig. Increasing",
      "sig_decreasing" = "Sig. Decreasing",
      "non_sig"        = "Non-significant"
    )
  )

p_counts <- ggplot(sum_long, aes(x = index, y = count, fill = category)) +
  geom_col(width = 0.72) +
  scale_fill_manual(
    values = c("Sig. Increasing" = "#1B4F72", "Sig. Decreasing" = "#B03A2E", "Non-significant" = "#CBD5E1"),
    name = "Trend Status"
  ) +
  labs(
    title = "Number of Provinces by Mann???Kendall Trend Significance",
    subtitle = "Annual precipitation indices across 9 provinces (alpha = 0.05, 1981???2025)",
    x = "Precipitation Index",
    y = "Number of Provinces"
  ) +
  theme_journal()

ggsave(file.path(fig_dir, "Fig_MK_Trend_Counts_EN.png"), plot = p_counts, width = 10.2, height = 5.8, dpi = 300)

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

open_dir_window(stage7_dir)

if (interactive()) {
  dev.new(width = 10.5, height = 6.2)
  print(p_heat)
}

if (!has_modmk) {
  message("Not: modifiedmk paketi kurulu degil. Hamed-Rao duyarlilik testi icin: install.packages('modifiedmk')")
}
message("7. Asama tamamlandi -> ", stage7_dir)