
# Changing Characteristics of Daily Precipitation Frequency, Intensity, and Persistence in Southeastern Türkiye (1981–2025)

### A NASA POWER-Based Assessment of Precipitation Extremes and Hydroclimatic Variability

---

## 1. Abstract

Precipitation change cannot be adequately described by examining annual or seasonal precipitation totals alone. Changes in the frequency of wet days, the intensity of rainfall events, the persistence of dry and wet spells, and the contribution of extreme precipitation events provide additional information about regional hydroclimatic variability.

This study investigates the temporal evolution of daily precipitation characteristics across nine provinces in Southeastern Türkiye during 1981–2025. Daily precipitation data will be obtained from the NASA Prediction of Worldwide Energy Resources (POWER) database.

The analysis focuses on four major dimensions of precipitation variability:

1. **Frequency:** Changes in the occurrence of wet and heavy precipitation days.
2. **Intensity:** Changes in daily and multi-day precipitation extremes.
3. **Persistence:** Changes in consecutive dry and wet periods.
4. **Temporal variability:** Changes in the annual and seasonal distribution of precipitation characteristics.

A set of internationally recognized precipitation indices will be calculated using daily precipitation records. Long-term changes will be evaluated through the Mann–Kendall trend test, Sen's slope estimator, and Pettitt change-point test.

The research will be conducted entirely in R, providing a reproducible and computationally accessible framework for examining precipitation characteristics in a semi-arid and Mediterranean-influenced climatic transition region.

---

## 2. Research Objectives

The primary objective is to determine whether the characteristics of daily precipitation have changed across Southeastern Türkiye between 1981 and 2025.

The specific objectives are:

- To identify changes in the annual frequency of wet days.
- To quantify temporal changes in heavy and very heavy precipitation events.
- To investigate changes in maximum daily and consecutive five-day precipitation.
- To determine whether consecutive dry periods have become longer or shorter.
- To examine changes in the persistence of consecutive wet periods.
- To evaluate whether precipitation intensity has changed independently of total precipitation.
- To identify statistically significant trends and potential change points.
- To compare the precipitation characteristics of nine provinces.

## 3. Study Area

The study covers nine provinces in Southeastern Türkiye.

| Province | Regional setting |
|---|---|
| Adıyaman | Transitional Mediterranean–continental climate |
| Batman | Southeastern continental climate |
| Diyarbakır | Semi-arid continental climate |
| Gaziantep | Mediterranean-influenced continental climate |
| Kilis | Mediterranean-influenced climate |
| Mardin | Semi-arid continental climate |
| Siirt | Transitional continental climate |
| Şırnak | Mountain-influenced continental climate |
| Şanlıurfa | Semi-arid continental climate |

The regional differences in elevation, topography, and climatic characteristics provide an opportunity to compare the spatial variability of daily precipitation behavior.

## 4. Data and Study Period

### 4.1. Data Source

Daily precipitation data will be obtained from:

**NASA POWER – Prediction of Worldwide Energy Resources**

Website: https://power.larc.nasa.gov/

Data access: https://power.larc.nasa.gov/data-access-viewer/

The principal precipitation parameter is:

| Parameter | Description | Unit |
|---|---|---|
| PRECTOTCORR | Bias-corrected precipitation | mm/day |

### 4.2. Temporal Coverage

- Start year: 1981
- End year: 2025
- Temporal resolution: Daily
- Spatial coverage: Nine provincial reference locations

The analysis will use a consistent daily time series for each provincial reference location.

### 4.3. Important Data Considerations

NASA POWER precipitation data represent gridded satellite and model-based estimates rather than direct measurements from individual meteorological stations.

Therefore:

- Missing dates will be identified before calculating annual indices.
- Duplicate dates will be removed.
- Negative or physically invalid precipitation values will be investigated.
- Leap years will be handled using actual calendar dates.
- Incomplete annual records will not be treated as complete observations.
- Extreme values will be inspected rather than automatically removed.
- Results will be interpreted with consideration of the limitations of gridded precipitation products.

Where independent meteorological station observations are available, they can be used for additional validation.

---

## 5. Methodology

The methodological framework consists of five main stages.

### 5.1. Daily Precipitation Data Processing

Daily precipitation records will be organized into a consistent data structure.

The following operations will be performed:

1. Data acquisition from NASA POWER.
2. Date conversion and chronological sorting.
3. Duplicate observation detection.
4. Missing-value assessment.
5. Daily precipitation quality control.
6. Annual and seasonal aggregation.
7. Preparation of province-specific time series.

A wet day will be defined as:

\[
RR \geq 1.0 \text{ mm}
\]

A dry day will be defined as:

\[
RR < 1.0 \text{ mm}
\]

These thresholds follow commonly used ETCCDI precipitation-index conventions.

### 5.2. Precipitation Indices

The study will calculate the following indices.

#### A. Precipitation Frequency

| Index | Definition | Unit |
|---|---|---|
| R1mm | Annual number of wet days (RR ≥ 1 mm) | Days |
| R10mm | Annual number of days with RR ≥ 10 mm | Days |
| R20mm | Annual number of days with RR ≥ 20 mm | Days |

These indicators will be used to investigate whether precipitation occurrence and the frequency of heavy rainfall events have changed.

#### B. Precipitation Intensity

| Index | Definition | Unit |
|---|---|---|
| SDII | Mean precipitation amount per wet day | mm/day |
| RX1day | Annual maximum one-day precipitation | mm |
| RX5day | Annual maximum consecutive five-day precipitation | mm |
| PRCPTOT | Annual precipitation accumulated on wet days | mm |

The Simple Daily Intensity Index will be calculated as:

\[
SDII = \frac{PRCPTOT}{R1mm}
\]

This indicator will help distinguish changes in precipitation intensity from changes in the number of wet days.

#### C. Precipitation Persistence

| Index | Definition | Unit |
|---|---|---|
| CDD | Maximum number of consecutive dry days | Days |
| CWD | Maximum number of consecutive wet days | Days |

CDD identifies the longest period with daily precipitation below 1 mm.

CWD identifies the longest period with daily precipitation equal to or greater than 1 mm.

These indices will be used to examine changes in the duration of dry and wet spells.

### 5.3. Annual and Seasonal Analysis

The calculated indices will initially be evaluated at the annual scale.

Seasonal precipitation characteristics will also be investigated:

- Winter: December–January–February
- Spring: March–April–May
- Summer: June–July–August
- Autumn: September–October–November

Seasonal indices will be calculated using the daily observations belonging to each season.

For winter, December will be assigned to the following winter year to ensure consistent seasonal grouping.

Annual and seasonal results will be compared to identify differences in precipitation behavior throughout the year.

### 5.4. Long-Term Trend Analysis

Three statistical approaches will be applied.

**Mann–Kendall Trend Test**

The Mann–Kendall test will be used to identify statistically significant monotonic trends.

The test statistic is:

\[
S = \sum_{i=1}^{n-1}\sum_{j=i+1}^{n}
\operatorname{sgn}(x_j-x_i)
\]

The standardized statistic will be evaluated at the 95% confidence level.

**Sen's Slope Estimator**

Sen's slope will quantify the magnitude and direction of temporal changes.

\[
Q = \operatorname{median}
\left(
\frac{x_j-x_i}{j-i}
\right)
\]

Positive slopes indicate increasing values, whereas negative slopes indicate decreasing values.

**Pettitt Change-Point Test**

The Pettitt test will be applied to identify potential abrupt changes in the annual index series.

Potential change points will be reported together with their statistical significance.

Because precipitation indices may exhibit serial dependence, autocorrelation diagnostics and an appropriate trend-test sensitivity analysis will also be considered.

### 5.5. Comparative Provincial Assessment

The nine provinces will be compared using:

- Long-term mean index values.
- Minimum and maximum annual values.
- Temporal standard deviations.
- Coefficients of variation.
- Mann–Kendall statistics.
- Sen's slope estimates.
- Pettitt change-point years.
- Seasonal differences.

This comparison will identify whether precipitation changes are regionally consistent or spatially heterogeneous.

---

## 6. Research Questions

The study is designed to address the following research questions:

**RQ1.** Has the annual frequency of wet days changed across Southeastern Türkiye during 1981–2025?

**RQ2.** Have heavy and very heavy precipitation events become more or less frequent?

**RQ3.** Has daily precipitation intensity changed independently of annual wet-day precipitation totals?

**RQ4.** Have consecutive dry periods become longer, indicating changes in dry-spell persistence?

**RQ5.** Have the duration and frequency of consecutive wet periods changed?

**RQ6.** Are the observed changes consistent across all nine provinces, or do substantial regional differences exist?

**RQ7.** Do seasonal precipitation characteristics exhibit different temporal trends?

---

## 7. Expected Scientific Contributions

The study aims to provide a detailed assessment of daily precipitation variability in Southeastern Türkiye.

Its main scientific contributions are expected to include:

1. A multi-index assessment of daily precipitation characteristics.
2. A distinction between precipitation frequency and precipitation intensity.
3. An evaluation of changes in dry and wet spell persistence.
4. Identification of potential changes in daily and multi-day precipitation extremes.
5. A comparative assessment of nine provinces.
6. A reproducible R-based methodological framework.

An important aspect of this research is the distinction between changes in total precipitation and changes in the temporal distribution of rainfall.

For example, annual precipitation totals may remain relatively stable while wet-day frequency decreases and daily precipitation intensity increases. Such a pattern would indicate a redistribution of precipitation rather than a simple increase or decrease in annual rainfall.

These relationships will be investigated empirically rather than assumed in advance.

---

## 8. R-Based Analytical Environment

The entire analytical workflow will be implemented in R.

### Main R Packages

| Package | Purpose |
|---|---|
| nasapower | NASA POWER data retrieval |
| dplyr | Data manipulation |
| tidyr | Data restructuring |
| lubridate | Date and time processing |
| ggplot2 | Scientific visualization |
| trend | Trend analysis |
| Kendall | Mann–Kendall testing |
| zyp | Trend estimation and sensitivity analysis |
| changepoint | Change-point analysis |
| climdex.pcic | Climate extreme indices |
| readr | Data import and export |
| openxlsx | Excel output |
| patchwork | Multi-panel figures |

The final package selection will depend on the implementation and compatibility of the index calculations.

---

## 9. Planned Figures

The following figures will be produced during the analysis.

| Figure | Description |
|---|---|
| Figure 1 | Annual precipitation totals for nine provinces |
| Figure 2 | Temporal changes in annual wet-day frequency |
| Figure 3 | Trends in heavy precipitation days (R10mm) |
| Figure 4 | Trends in very heavy precipitation days (R20mm) |
| Figure 5 | Temporal variability of SDII |
| Figure 6 | Changes in annual maximum daily precipitation (RX1day) |
| Figure 7 | Changes in annual maximum five-day precipitation (RX5day) |
| Figure 8 | Temporal evolution of consecutive dry days (CDD) |
| Figure 9 | Temporal evolution of consecutive wet days (CWD) |
| Figure 10 | Provincial comparison of Sen's slope estimates |
| Figure 11 | Seasonal precipitation-index comparisons |
| Figure 12 | Provincial comparison of change-point years |

All figures will be generated in publication-oriented formats and saved in the repository.

---

## 10. Planned Repository Structure

```text
Daily-Precipitation-Characteristics-Southeastern-Turkiye/
│
├── README.md
│
├── R/
│   ├── 01_data_acquisition.R
│   ├── 02_data_quality_control.R
│   ├── 03_precipitation_indices.R
│   ├── 04_annual_seasonal_analysis.R
│   ├── 05_trend_analysis.R
│   ├── 06_change_point_analysis.R
│   ├── 07_provincial_comparison.R
│   └── 08_visualization.R
│
├── Data/
│   ├── Raw/
│   └── Processed/
│
├── Results/
│   ├── Tables/
│   └── Statistical_Results/
│
├── Figures/
│
└── LICENSE
```

---

## 11. Reproducibility and Data Management

All data-processing and statistical procedures will be implemented through reproducible R scripts.

The project will maintain a distinction between:

- Raw daily precipitation records.
- Quality-controlled precipitation data.
- Annual and seasonal precipitation indices.
- Statistical trend outputs.
- Final figures and comparative tables.

Intermediate and final datasets will be exported in CSV and Excel formats.

The analysis will be designed to minimize unnecessary computational requirements and avoid dependence on complex geospatial processing.

---

## 12. Limitations

Several limitations will be considered when interpreting the results.

First, NASA POWER precipitation estimates may differ from ground-based observations, particularly during localized and extreme precipitation events.

Second, gridded precipitation estimates may smooth local rainfall variability.

Third, statistical trends do not independently establish the physical causes of observed precipitation changes.

Fourth, the significance of trend estimates may be influenced by serial correlation and the relatively limited length of the annual index series.

Consequently, the findings will be interpreted as evidence of changes in estimated daily precipitation characteristics rather than direct proof of anthropogenic attribution.

---

## 13. Conclusion

This research will examine the changing characteristics of daily precipitation across nine provinces in Southeastern Türkiye during 1981–2025.

By integrating precipitation frequency, intensity, persistence, and extreme-event indices, the study will provide a more comprehensive understanding of regional precipitation variability than analyses based exclusively on annual precipitation totals.

The combination of NASA POWER daily data, ETCCDI-based indicators, non-parametric trend analysis, change-point detection, and reproducible R programming will establish a systematic framework for regional hydroclimatic assessment.

---

## 14. Data Source and Methodological References

- NASA POWER Project: https://power.larc.nasa.gov/
- NASA POWER Data Access Viewer: https://power.larc.nasa.gov/data-access-viewer/
- Copernicus Climate Change Service – Climate Indices Dictionary: https://surfobs.climate.copernicus.eu/userguidance/indicesdictionary.php
- ETCCDI precipitation-index methodology: https://www.climdex.org/

### Selected Methodological Literature

- Mann, H. B. (1945). Nonparametric tests against trend. *Econometrica*.
- Kendall, M. G. (1975). *Rank Correlation Methods*.
- Sen, P. K. (1968). Estimates of the regression coefficient based on Kendall's tau. *Journal of the American Statistical Association*.
- Pettitt, A. N. (1979). A non-parametric approach to the change-point problem. *Applied Statistics*.

---

## Project Information

**Research Topic:** Daily Precipitation Variability and Extremes

**Study Area:** Southeastern Türkiye

**Study Period:** 1981–2025

**Data Source:** NASA POWER

**Programming Language:** R

**Methodological Framework:** ETCCDI Precipitation Indices, Mann–Kendall, Sen's Slope, and Pettitt Change-Point Analysis.

**Prepared by:** Ahmet Solmaz

**Research Focus:** Climatology, Hydroclimatology, Precipitation Extremes, and Climate Variability.
