library(dplyr)
library(readr)
library(tidyr)
library(openxlsx)
library(ggplot2)
library(trend)

# ---------------------------------------------------------
# 1. Yeni ????kt?? klas??r?? (9. A??ama)
# ---------------------------------------------------------
stage9_dir <- file.path(getwd(), "Outputs", "Stage9_Pettitt_Changepoint")
fig_dir    <- file.path(stage9_dir, "Figures_EN")
dir.create(stage9_dir, recursive = TRUE, showWarnings = FALSE)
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

index_cols <- c("PRCPTOT", "R1mm", "R10mm", "R20mm", "SDII", "RX1day", "RX5day", "CDD", "CWD")
present_indices <- intersect(index_cols, names(annual_df))

# ---------------------------------------------------------
# 2. Pettitt k??r??lma noktas?? fonksiyonu (v ve cp_idx g??venli)
# ---------------------------------------------------------
run_pettitt_suite <- function(years, x, alpha = 0.05) {
  keep <- !is.na(years) & !is.na(x)
  y <- as.integer(years[keep])
  v <- as.numeric(x[keep])
  n <- length(v)
  
  empty_tbl <- tibble(
    n_valid      = n,
    cp_year      = NA_integer_,
    pettitt_U    = NA_real_,
    p_value      = NA_real_,
    sig_p05      = FALSE,
    mean_pre     = NA_real_,
    mean_post    = NA_real_,
    diff_abs     = NA_real_,
    diff_pct     = NA_real_,
    shift_dir_tr = "Yetersiz veri",
    shift_dir_en = "Insufficient data"
  )
  
  if (n < 10 || length(unique(v)) < 3) {
    return(empty_tbl)
  }
  
  pt <- tryCatch(trend::pettitt.test(v), error = function(e) NULL)
  if (is.null(pt)) {
    return(empty_tbl)
  }
  
  cp_idx <- suppressWarnings(as.integer(pt$estimate[1]))
  if (length(cp_idx) != 1L || is.na(cp_idx) || cp_idx < 1L || cp_idx > n) {
    cp_idx <- which.max(abs(v - mean(v, na.rm = TRUE)))
  }
  
  cp_year <- y[cp_idx]
  u_stat  <- unname(as.numeric(pt$statistic[1]))
  p_val   <- as.numeric(pt$p.value[1])
  
  pre_vals  <- v[seq_len(cp_idx)]
  post_vals <- if (cp_idx < n) v[(cp_idx + 1L):n] else NA_real_
  
  m_pre  <- mean(pre_vals, na.rm = TRUE)
  m_post <- mean(post_vals, na.rm = TRUE)
  d_abs  <- m_post - m_pre
  d_pct  <- if (!is.na(m_pre) && abs(m_pre) > 1e-9) 100 * d_abs / abs(m_pre) else NA_real_
  
  dir_tr <- dplyr::case_when(
    is.na(d_abs) ~ "Belirsiz",
    d_abs > 0    ~ "Art????",
    d_abs < 0    ~ "Azal????",
    TRUE         ~ "De??i??im yok"
  )
  dir_en <- dplyr::case_when(
    is.na(d_abs) ~ "Undetermined",
    d_abs > 0    ~ "Increasing",
    d_abs < 0    ~ "Decreasing",
    TRUE         ~ "No change"
  )
  
  tibble(
    n_valid      = n,
    cp_year      = cp_year,
    pettitt_U    = round(u_stat, 2),
    p_value      = round(p_val, 5),
    sig_p05      = isTRUE(p_val < alpha),
    mean_pre     = round(m_pre, 3),
    mean_post    = round(m_post, 3),
    diff_abs     = round(d_abs, 3),
    diff_pct     = round(d_pct, 2),
    shift_dir_tr = dir_tr,
    shift_dir_en = dir_en
  )
}

pettitt_results <- annual_df %>%
  pivot_longer(cols = all_of(present_indices), names_to = "index", values_to = "value") %>%
  group_by(province, province_en, index) %>%
  summarise(res = list(run_pettitt_suite(year, value, alpha = 0.05)), .groups = "drop") %>%
  unnest(res) %>%
  mutate(index = factor(index, levels = index_cols)) %>%
  arrange(province_en, index)

pettitt_sig <- pettitt_results %>% filter(sig_p05)

pettitt_index_summary <- pettitt_results %>%
  group_by(index) %>%
  summarise(
    n_sig_cp      = sum(sig_p05, na.rm = TRUE),
    median_cp_yr  = suppressWarnings(as.integer(round(median(cp_year[sig_p05], na.rm = TRUE)))),
    sig_inc       = sum(sig_p05 & diff_abs > 0, na.rm = TRUE),
    sig_dec       = sum(sig_p05 & diff_abs < 0, na.rm = TRUE),
    mean_diff_sig = round(mean(diff_abs[sig_p05], na.rm = TRUE), 3),
    .groups = "drop"
  )

# ---------------------------------------------------------
# 3. CSV ve ??l Bazl?? ??ok Sayfal?? Excel ????kt??lar??
# ---------------------------------------------------------
write_csv(pettitt_results,       file.path(stage9_dir, "Stage9_Pettitt_All_Results.csv"))
write_csv(pettitt_sig,           file.path(stage9_dir, "Stage9_Pettitt_Significant_p05.csv"))
write_csv(pettitt_index_summary, file.path(stage9_dir, "Stage9_Pettitt_Index_Summary.csv"))

wb <- createWorkbook()
hdr <- createStyle(textDecoration = "bold", fgFill = "#16324F", fontColour = "#FFFFFF", halign = "center")

addWorksheet(wb, "Summary_By_Index")
writeData(wb, "Summary_By_Index", pettitt_index_summary, headerStyle = hdr)
setColWidths(wb, "Summary_By_Index", cols = 1:ncol(pettitt_index_summary), widths = "auto")

addWorksheet(wb, "All_Provinces")
writeData(wb, "All_Provinces", pettitt_results, headerStyle = hdr)
setColWidths(wb, "All_Provinces", cols = 1:ncol(pettitt_results), widths = "auto")

addWorksheet(wb, "Significant_p05")
writeData(wb, "Significant_p05", pettitt_sig, headerStyle = hdr)
setColWidths(wb, "Significant_p05", cols = 1:ncol(pettitt_sig), widths = "auto")

for (prov in sort(unique(pettitt_results$province_en))) {
  sub_p <- pettitt_results %>% filter(province_en == prov)
  addWorksheet(wb, prov)
  writeData(wb, prov, sub_p, headerStyle = hdr)
  setColWidths(wb, prov, cols = 1:ncol(sub_p), widths = "auto")
}

excel_out <- file.path(stage9_dir, "Stage9_Pettitt_Changepoints_1981_2025.xlsx")
saveWorkbook(wb, excel_out, overwrite = TRUE)

# ---------------------------------------------------------
# 4. ??ngilizce, Makale Kalitesinde Grafikler (300 DPI)
# ---------------------------------------------------------
theme_journal <- function(base_size = 10.5) {
  theme_classic(base_size = base_size) +
    theme(
      panel.grid.major = element_line(color = "#E5E7EB", linewidth = 0.35),
      panel.grid.minor = element_blank(),
      strip.background = element_rect(fill = "#F8FAFC", color = "#334155", linewidth = 0.6),
      strip.text       = element_text(face = "bold", size = 9.5, color = "#0F172A"),
      plot.title       = element_text(face = "bold", size = 12.5, color = "#0F172A"),
      plot.subtitle    = element_text(size = 9.5, color = "#475569"),
      plot.caption     = element_text(size = 8, color = "#64748B", hjust = 0),
      axis.title       = element_text(face = "bold", size = 10, color = "#0F172A"),
      legend.position  = "top",
      legend.title     = element_text(face = "bold", size = 9)
    )
}

p_cp <- ggplot(pettitt_results, aes(x = cp_year, y = province_en)) +
  geom_point(aes(color = shift_dir_en, shape = sig_p05, size = sig_p05), alpha = 0.9) +
  scale_color_manual(
    values = c("Increasing" = "#1B4F72", "Decreasing" = "#B03A2E", "No change" = "#64748B", "Undetermined" = "#94A3B8"),
    name = "Shift Direction"
  ) +
  scale_shape_manual(values = c("TRUE" = 16, "FALSE" = 1), labels = c("TRUE" = "p < 0.05", "FALSE" = "p >= 0.05"), name = "Significance") +
  scale_size_manual(values = c("TRUE" = 3.1, "FALSE" = 2.0), guide = "none") +
  facet_wrap(~index, ncol = 3) +
  scale_x_continuous(limits = c(1981, 2025), breaks = seq(1985, 2025, by = 10)) +
  labs(
    title = "Pettitt Change-Point Years Across Nine Provinces (1981???2025)",
    subtitle = "Filled circles indicate statistically significant shifts (alpha = 0.05)",
    x = "Change-Point Year",
    y = NULL,
    caption = "Source: NASA POWER (PRECTOTCORR). Pre- and post-shift means are reported in the Excel tables."
  ) +
  theme_journal()

ggsave(file.path(fig_dir, "Fig_Pettitt_Changepoint_Years_EN.png"), plot = p_cp, width = 12.2, height = 8.0, dpi = 300)

p_pct <- ggplot(pettitt_results, aes(x = index, y = province_en, fill = diff_pct)) +
  geom_tile(color = "white", linewidth = 0.65) +
  geom_text(aes(label = if_else(sig_p05, sprintf("%+.1f%%*", diff_pct), sprintf("%+.1f%%", diff_pct))),
            size = 2.9, fontface = "bold", color = "#0F172A") +
  scale_fill_gradient2(low = "#B03A2E", mid = "#F8FAFC", high = "#1B4F72", midpoint = 0, name = "Shift (%)") +
  labs(
    title = "Relative Mean Shift After Pettitt Change-Point (%)",
    subtitle = "Asterisk (*) denotes statistically significant change-points at alpha = 0.05",
    x = "Precipitation Index",
    y = "Province"
  ) +
  theme_journal() +
  theme(panel.grid = element_blank())

ggsave(file.path(fig_dir, "Fig_Pettitt_Relative_Shift_Heatmap_EN.png"), plot = p_pct, width = 10.8, height = 6.2, dpi = 300)

# ---------------------------------------------------------
# 5. Yeni klas??r penceresi + grafik penceresi a??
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

open_dir_window(stage9_dir)

if (interactive()) {
  tryCatch({
    dev.new(width = 11.5, height = 7.5)
    print(p_cp)
  }, error = function(e) invisible(NULL))
}

message("9. Asama tamamlandi -> ", stage9_dir)