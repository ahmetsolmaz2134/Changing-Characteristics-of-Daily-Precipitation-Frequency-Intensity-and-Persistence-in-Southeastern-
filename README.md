# Changing Characteristics of Daily Precipitation Frequency, Intensity, and Persistence in Southeastern Türkiye (1981–2025)

**Author:** Ahmet Solmaz  
**Study period:** 1981–2025 (45 years)  
**Study area:** Adıyaman, Batman, Diyarbakır, Gaziantep, Kilis, Mardin, Şanlıurfa, Siirt, and Şırnak, Türkiye  
**Analytical design:** Annual and seasonal precipitation indices, descriptive variability, Mann–Kendall trend testing, Hamed–Rao modified Mann–Kendall sensitivity analysis, Sen's slope estimation, and Pettitt change-point detection.

---

## Abstract

This study examines the temporal variability, frequency, intensity, persistence, and potential regime shifts of daily precipitation in nine provinces of Southeastern Türkiye over the 45-year period 1981–2025. The analytical dataset comprises 405 province-year records (nine provinces × 45 years), with a reported completeness ratio of 1.00 for the annual series. Nine precipitation indices were evaluated: annual wet-day precipitation total (PRCPTOT), wet-day frequency (R1mm), heavy precipitation days (R10mm), very heavy precipitation days (R20mm), simple daily intensity index (SDII), annual maximum one-day precipitation (RX1day), annual maximum consecutive five-day precipitation (RX5day), maximum consecutive dry days (CDD), and maximum consecutive wet days (CWD).

The regional mean PRCPTOT was **432.44 mm yr⁻¹**, and its fitted regional linear trend was **+17.73 mm decade⁻¹**. Regional means were **6.09 mm day⁻¹** for SDII, **29.92 mm** for RX1day, **55.17 mm** for RX5day, **2.27 days yr⁻¹** for R20mm, **89.93 days** for CDD, and **7.00 days** for CWD. The strongest provincial mean annual precipitation totals occurred in Batman (487.43 mm), Kilis (484.78 mm), and Siirt (480.75 mm), whereas Şanlıurfa had the lowest mean (341.86 mm) and the longest mean dry spell (113.98 days).

At the province-index scale, classical Mann–Kendall testing identified **18 statistically significant trends among 81 series** (17 increasing and one decreasing). Hamed–Rao modified testing identified **22 significant series**. Pettitt's test detected **19 significant change points**, comprising 18 upward shifts and one downward shift. Significant PRCPTOT increases were detected in Şanlıurfa, Siirt, and Şırnak. The most pronounced Sen's slope estimates for PRCPTOT were +33.21 mm decade⁻¹ in Siirt and +32.63 mm decade⁻¹ in Şırnak. The seasonal analysis indicates that winter and spring dominate the regional precipitation regime, while summer is markedly dry. These results demonstrate substantial spatial heterogeneity and a combination of gradual changes and abrupt shifts in precipitation characteristics across Southeastern Türkiye.

**Keywords:** daily precipitation; precipitation extremes; precipitation frequency; precipitation intensity; dry spells; wet spells; Mann–Kendall; Hamed–Rao; Sen's slope; Pettitt test; Southeastern Türkiye; hydroclimatology.

## 1. Introduction

Precipitation is a principal control on regional water availability, soil-moisture recharge, agricultural production, hydrological response, and the occurrence of droughts and floods. Changes in annual precipitation totals alone do not fully describe hydroclimatic change. Similar annual totals may arise from very different daily precipitation regimes: one may be characterized by frequent low-intensity events, whereas another may depend on fewer, more intense events separated by longer dry intervals. Consequently, precipitation frequency, intensity, extremes, and persistence should be examined together.

Daily precipitation indices provide a structured framework for describing these complementary dimensions. PRCPTOT characterizes the accumulated wet-day precipitation amount; R1mm, R10mm, and R20mm represent the frequency of wet, heavy, and very heavy precipitation days; SDII describes mean precipitation intensity on wet days; RX1day and RX5day quantify short-duration extreme accumulations; and CDD and CWD describe the persistence of dry and wet conditions. Their joint assessment can reveal changes that are not evident from annual totals alone.

Southeastern Türkiye is a climatically heterogeneous region in which the Mediterranean-influenced western and southern sectors and the more continental/elevated eastern sectors exhibit different precipitation seasonality and variability. The nine-province design adopted here allows the analysis to compare both regional-scale behavior and local contrasts, rather than treating the region as a spatially uniform unit.

The principal objectives are to:

1. Quantify the 1981–2025 climatology and interannual variability of nine daily precipitation indices.
2. Compare their spatial distributions among the nine provinces.
3. Characterize the seasonal concentration of precipitation.
4. Identify monotonic trends and estimate their magnitudes.
5. Evaluate the sensitivity of trend decisions to lag-1 autocorrelation.
6. Detect abrupt distributional shifts using Pettitt's change-point test.

## 2. Study Area

The study covers nine provinces in Southeastern Türkiye: Adıyaman, Batman, Diyarbakır, Gaziantep, Kilis, Mardin, Şanlıurfa, Siirt, and Şırnak. The province-level design is important because precipitation totals, wet-day frequencies, extreme-event magnitudes, and dry-spell persistence differ substantially across the region. The results show a broad contrast between relatively high mean annual precipitation in Batman, Kilis, and Siirt and lower mean precipitation and longer dry spells in Şanlıurfa and Mardin.

The present analysis is based on the province-level precipitation series supplied with the project. The accompanying result exports do not identify the original observational or gridded precipitation product, station network, spatial aggregation procedure, or quality-control protocol. These metadata should be added before the work is submitted as a journal article, so that the data provenance and spatial representativeness can be reproduced independently.

## 3. Data and Methods

### 3.1. Temporal and spatial coverage

- **Temporal coverage:** 1981–2025 inclusive (45 annual values per province).
- **Spatial coverage:** nine provinces.
- **Annual dataset:** 405 province-year records.
- **Seasonal dataset:** 1,620 province-season-year records.
- **Annual anomaly dataset:** 3,645 records across the nine indices and nine provinces.
- **Completeness:** the supplied annual data report a completeness ratio of 1.00.
- **Indices:** nine annual precipitation indices.

### 3.2. Precipitation indices

| Index | Full name / interpretation | Unit |
|---|---|---|
| PRCPTOT | Annual total precipitation on wet days | mm yr⁻¹ |
| R1mm | Number of days with precipitation ≥ 1 mm | days yr⁻¹ |
| R10mm | Number of days with precipitation ≥ 10 mm | days yr⁻¹ |
| R20mm | Number of days with precipitation ≥ 20 mm | days yr⁻¹ |
| SDII | PRCPTOT divided by the number of wet days; mean precipitation amount per wet day | mm day⁻¹ |
| RX1day | Maximum one-day precipitation amount in a year | mm |
| RX5day | Maximum precipitation accumulated over five consecutive days in a year | mm |
| CDD | Maximum number of consecutive dry days (daily precipitation < 1 mm) | days |
| CWD | Maximum number of consecutive wet days (daily precipitation ≥ 1 mm) | days |

The threshold descriptions above follow the conventional interpretation of these precipitation indices. The supplied result tables do not contain the original daily series or a separate methodological metadata file; therefore, threshold handling, missing-day treatment, and the exact season-year allocation should be documented in the project repository's reproducibility materials.

### 3.3. Descriptive statistics and variability

For each province-index series, the supplied outputs include the sample mean, standard deviation, coefficient of variation (CV), median, interquartile range, minimum, maximum, the years of the minimum and maximum, and the 10th and 90th percentiles. The coefficient of variation is calculated as:

$$
CV = 100 \times \frac{s}{\bar{x}}
$$

where $s$ is the standard deviation and $\bar{x}$ is the arithmetic mean. A larger CV indicates greater relative interannual variability, not necessarily a larger absolute precipitation amount.

### 3.4. Mann–Kendall trend test

The non-parametric Mann–Kendall (MK) test was used to evaluate the presence and direction of monotonic trends. The test statistic is:

$$
S = \sum_{i=1}^{n-1}\sum_{j=i+1}^{n}\operatorname{sgn}(x_j-x_i)
$$

The Kendall rank correlation coefficient is reported as $\tau$. Statistical significance was evaluated at $p < 0.05$. A positive $\tau$ indicates an increasing tendency, whereas a negative $\tau$ indicates a decreasing tendency. A non-significant result is not interpreted as proof of no change; it indicates that the tested series does not provide sufficient evidence for a monotonic trend at the selected significance level.

### 3.5. Hamed–Rao modified Mann–Kendall test

Because serial dependence can affect the variance of the MK statistic, lag-1 autocorrelation was screened and a Hamed–Rao modified MK procedure was included as a sensitivity analysis. The modified p-values are reported alongside classical MK p-values. The two tests are not interchangeable: the classical result is retained as the primary unadjusted assessment, while the modified result indicates whether the inference is sensitive to the autocorrelation adjustment.

### 3.6. Sen's slope estimator

Trend magnitude was quantified using Sen's slope, the median of pairwise slopes:

$$
Q_{ij} = \frac{x_j-x_i}{j-i}, \quad i < j
$$

The annual slope is expressed in the native index unit per year. The decade-scale slope is obtained by multiplying the annual estimate by ten. The supplied Stage 8 outputs also include 95% confidence limits. The confidence limits are retained in annual units in the detailed results table; decade-scale estimates are reported where indicated.

### 3.7. Pettitt change-point test

Pettitt's test was applied to identify a potential single change point in the distribution of each province-index series. The test is non-parametric and evaluates whether the observations before and after a candidate year may originate from different distributions. The reported change-point year, p-value, and percentage difference between the pre- and post-change periods are used to characterize the detected shifts.

A statistically significant Pettitt result indicates evidence of a distributional change, but it does not independently establish the physical cause of that change. Potential drivers such as atmospheric circulation, regional climate variability, land-surface changes, or observational inhomogeneities require separate investigation.

### 3.8. Seasonal analysis

Seasonal precipitation characteristics were evaluated for winter, spring, summer, and autumn. Seasonal precipitation totals, precipitation shares, heavy precipitation frequency, maximum one-day precipitation, and dry-spell characteristics were compared across the nine provinces.

The seasonal results are interpreted as indicators of the timing and concentration of precipitation within the annual cycle. Because the seasonal precipitation totals in the supplied results do not exactly reproduce the annual totals, this discrepancy is explicitly retained as a data-quality and reproducibility consideration rather than being adjusted without supporting information.

## 4. Results

### 4.1. Regional climatology and annual linear tendencies

The regional mean annual PRCPTOT for 1981–2025 was **432.44 mm yr⁻¹**. The regional linear tendency was positive, with an estimated slope of **+17.73 mm decade⁻¹**. The regional mean and fitted slope provide a broad summary of the precipitation regime, although province-level trend tests demonstrate that the direction and statistical significance of change are not spatially uniform.

| Index | Regional mean | Unit | Regional linear slope per decade |
|---|---:|---|---:|
| PRCPTOT | 432.44 | mm yr⁻¹ | +17.73 |
| R1mm | 70.57 | days yr⁻¹ | +0.79 |
| R10mm | 11.64 | days yr⁻¹ | +0.81 |
| R20mm | 2.27 | days yr⁻¹ | +0.35 |
| SDII | 6.09 | mm day⁻¹ | +0.17 |
| RX1day | 29.92 | mm | +1.09 |
| RX5day | 55.17 | mm | +3.11 |
| CDD | 89.93 | days | -1.90 |
| CWD | 7.00 | days | +0.19 |

PRCPTOT averaged **432.44 mm yr⁻¹**, with a fitted regional linear slope of **+17.73 mm decade⁻¹**. The positive slope indicates an upward tendency in the regional annual mean, but the slope alone does not establish statistical significance. In the province-level MK analysis, only three provinces show statistically significant PRCPTOT increases.

Intensity-related indices also show positive regional linear slopes: SDII (+0.17 mm day⁻¹ decade⁻¹), RX1day (+1.09 mm decade⁻¹), and RX5day (+3.11 mm decade⁻¹). The regional linear slopes for R1mm, R10mm, and R20mm are +0.79, +0.81, and +0.35 days decade⁻¹, respectively. CDD has a negative fitted slope (-1.90 days decade⁻¹), whereas CWD has a small positive slope (+0.19 days decade⁻¹). These regional summaries describe average direction and magnitude; they do not imply that all provinces share the same trend.

### 4.2. Regional wet and dry years

The five driest and five wettest years are identified from the annual regional mean PRCPTOT series.

| Rank | Driest year | Regional PRCPTOT (mm) | Wettest year | Regional PRCPTOT (mm) |
|---:|---:|---:|---:|---:|
| 1 | 1989 | 243.90 | 2018 | 666.12 |
| 2 | 1990 | 259.56 | 2019 | 641.70 |
| 3 | 2021 | 267.35 | 2003 | 610.45 |
| 4 | 2017 | 317.10 | 2001 | 576.29 |
| 5 | 2025 | 323.57 | 2012 | 571.96 |

The regional minimum occurred in 1989 (243.90 mm), followed by 1990 (259.56 mm) and 2021 (267.35 mm). The highest regional annual mean occurred in 2018 (666.12 mm), followed by 2019 (641.70 mm) and 2003 (610.45 mm). The occurrence of both early-period and recent dry years indicates that interannual variability remains an important feature of the regional precipitation regime.

### 4.3. Province-level mean precipitation characteristics

Table 3 compares the 45-year mean of each index among the nine provinces. Values represent the mean annual index value, except SDII, which is expressed in mm per wet day.

| Province | PRCPTOT | R1mm | R10mm | R20mm | SDII | RX1day | RX5day | CDD | CWD |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Adıyaman | 399.73 | 68.93 | 10.00 | 2.11 | 5.78 | 27.04 | 48.98 | 86.07 | 6.18 |
| Batman | 487.43 | 76.60 | 13.71 | 2.49 | 6.34 | 31.84 | 60.02 | 85.44 | 7.69 |
| Diyarbakır | 468.14 | 73.51 | 13.42 | 2.71 | 6.34 | 29.29 | 57.34 | 87.04 | 7.29 |
| Gaziantep | 427.58 | 66.93 | 12.29 | 2.51 | 6.34 | 29.79 | 56.11 | 88.16 | 6.67 |
| Kilis | 484.78 | 77.44 | 13.62 | 2.47 | 6.22 | 31.32 | 58.51 | 63.93 | 7.80 |
| Mardin | 389.14 | 65.02 | 10.44 | 1.78 | 5.97 | 26.89 | 51.56 | 110.27 | 7.04 |
| Şanlıurfa | 341.86 | 58.58 | 8.09 | 2.02 | 5.75 | 26.68 | 48.24 | 113.98 | 6.07 |
| Siirt | 480.75 | 79.29 | 12.51 | 2.40 | 6.04 | 32.84 | 59.85 | 82.40 | 7.62 |
| Şırnak | 412.61 | 68.80 | 10.69 | 1.93 | 5.98 | 33.56 | 55.94 | 92.04 | 6.67 |

Batman has the highest mean PRCPTOT (487.43 mm), followed closely by Kilis (484.78 mm) and Siirt (480.74 mm). Şanlıurfa has the lowest mean annual precipitation (341.85 mm), the lowest mean R1mm (58.58 days), the lowest mean R10mm (8.09 days), and the lowest mean SDII (5.76 mm day⁻¹). Its mean CDD (113.98 days) is the highest among the provinces. Mardin also exhibits a comparatively long mean CDD (110.27 days), reinforcing the contrast between the drier southern/western interior and provinces with higher annual precipitation totals.

For extreme daily precipitation, Şırnak has the highest mean RX1day (33.56 mm), while Batman has the highest mean RX5day (60.02 mm). Kilis has the highest mean CWD (7.80 days), whereas Şanlıurfa has the lowest (6.07 days). These contrasts show that the spatial ranking of annual totals is not identical to the ranking of extreme-event magnitude or wet-spell persistence.

### 4.4. Interannual variability and extremes

PRCPTOT variability is substantial across the region. The mean provincial CV reported in the comparative summary is 25.84%. At the provincial scale, the highest PRCPTOT CV occurs in Şanlıurfa (35.55%), followed by Gaziantep (29.33%); the lowest occurs in Batman (22.02%) and Mardin (23.01%). The high CV in Şanlıurfa reflects large relative fluctuations around a comparatively low mean annual precipitation total.

The most pronounced relative variability in RX1day is observed in Kilis (CV = 57.96%) and Siirt (49.29%). Such values indicate that annual maximum one-day precipitation is highly variable relative to its long-term mean. The largest observed RX1day value is 139.86 mm in Kilis (2020), markedly higher than the corresponding maximum values in most other provinces. This single extreme should be interpreted in the context of the full series and not as a typical annual event.

| Province | PRCPTOT mean (mm) | SD (mm) | CV (%) | Minimum (mm; year) | Maximum (mm; year) | P10 (mm) | P90 (mm) |
|---|---:|---:|---:|---:|---:|---:|---:|
| Adıyaman | 399.73 | 106.82 | 26.72 | 220.16 (1999) | 699.84 (2018) | 279.21 | 494.97 |
| Batman | 487.43 | 107.35 | 22.02 | 256.04 (1989) | 762.67 (2003) | 350.45 | 621.13 |
| Diyarbakır | 468.14 | 109.04 | 23.29 | 247.31 (2021) | 703.57 (2018) | 323.75 | 610.49 |
| Gaziantep | 427.58 | 125.39 | 29.33 | 207.84 (2025) | 741.29 (2018) | 280.31 | 592.80 |
| Kilis | 484.78 | 125.45 | 25.88 | 216.96 (2025) | 813.25 (2012) | 365.30 | 643.01 |
| Mardin | 389.14 | 89.52 | 23.01 | 182.78 (2021) | 582.95 (2018) | 281.50 | 478.49 |
| Şanlıurfa | 341.85 | 121.53 | 35.55 | 168.22 (1990) | 754.75 (2019) | 218.55 | 472.90 |
| Siirt | 480.74 | 113.11 | 23.53 | 278.58 (1989) | 761.50 (2003) | 327.22 | 621.91 |
| Şırnak | 412.61 | 95.91 | 23.24 | 249.11 (1995) | 632.05 (2003) | 280.08 | 537.74 |

The year of the provincial minimum and maximum also varies spatially. The annual precipitation minimum occurred in 1989 in Batman and Siirt, in 1990 in Şanlıurfa, and in 2021 in Diyarbakır and Mardin. The largest annual totals occurred in 2018 in Adıyaman, Diyarbakır, Gaziantep, and Mardin; in 2003 in Batman, Siirt, and Şırnak; and in 2012 in Kilis. This asynchronous behavior indicates that regional wet and dry years are not perfectly synchronized across all provinces.

### 4.5. Seasonal precipitation regime

At the regional level, winter has the highest mean seasonal precipitation total (183.30 mm), followed by spring (146.44 mm), autumn (88.62 mm), and summer (12.21 mm). The mean province-specific precipitation shares are 42.26% in winter, 33.77% in spring, 21.15% in autumn, and 2.82% in summer.

| Season | Mean seasonal PRCPTOT (mm) | Mean of provincial shares (%) | Mean R10mm (days) | Mean RX1day (mm) | Mean CDD (days) |
|---|---:|---:|---:|---:|---:|
| Winter | 183.30 | 42.26 | 5.41 | 23.20 | 15.43 |
| Spring | 146.44 | 33.77 | 3.59 | 21.37 | 18.07 |
| Autumn | 88.62 | 21.15 | 2.43 | 19.89 | 32.77 |
| Summer | 12.21 | 2.82 | 0.16 | 4.95 | 66.56 |

Winter contributes the largest share of annual precipitation in all nine provinces. The highest winter shares occur in Şanlıurfa (47.01%) and Gaziantep (46.89%), whereas Siirt has the lowest winter share (38.68%). Spring is particularly important in Siirt (37.91%), Şırnak (37.58%), Batman (37.17%), and Diyarbakır (36.34%). The summer contribution is very small throughout the study area, ranging from 1.69% in Şanlıurfa to 4.65% in Kilis.

The seasonal CDD mean is highest in summer (66.56 days), consistent with the strong seasonal concentration of precipitation in the cool half of the year. Winter has the highest mean R10mm (5.41 days) and RX1day (23.20 mm), indicating that heavy precipitation days and the largest one-day accumulations are concentrated primarily in the wet season.

#### Province-by-season detail

The following table reports seasonal mean PRCPTOT, summer CDD, and selected seasonal SDII values for each province.

| Province | Winter PRCPTOT | Spring PRCPTOT | Summer PRCPTOT | Autumn PRCPTOT | Summer CDD | Winter SDII | Spring SDII | Autumn SDII |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Adıyaman | 160.06 | 135.55 | 14.05 | 88.71 | 65.67 | 5.87 | 5.53 | 6.22 |
| Batman | 198.12 | 180.75 | 12.74 | 93.70 | 63.33 | 6.69 | 6.06 | 6.60 |
| Diyarbakır | 186.19 | 171.56 | 12.60 | 95.76 | 64.13 | 6.56 | 6.07 | 6.76 |
| Gaziantep | 202.13 | 122.03 | 11.40 | 90.70 | 66.09 | 6.92 | 5.67 | 6.50 |
| Kilis | 222.08 | 128.28 | 22.95 | 110.27 | 55.82 | 6.98 | 5.59 | 6.11 |
| Mardin | 166.26 | 139.46 | 6.95 | 73.95 | 77.11 | 6.14 | 5.71 | 6.14 |
| Şanlıurfa | 161.06 | 104.96 | 5.39 | 68.62 | 77.31 | 6.09 | 5.32 | 5.83 |
| Siirt | 187.44 | 181.21 | 14.16 | 95.75 | 61.67 | 6.20 | 5.82 | 6.52 |
| Şırnak | 166.36 | 154.17 | 9.63 | 80.09 | 67.87 | 6.13 | 5.78 | 6.34 |

A clear west–east contrast is visible in seasonal concentration. Gaziantep and Kilis show strong winter dominance, with winter precipitation shares of 46.89% and 45.09%, respectively. Şanlıurfa has the strongest winter concentration (47.01%) and the lowest summer share (1.69%). In contrast, Siirt and Şırnak have relatively balanced winter and spring contributions, with spring shares of 37.91% and 37.58%. Summer CDD is longest in Şanlıurfa (77.31 days) and Mardin (77.11 days), while Kilis has the shortest summer CDD among the nine provinces (55.82 days).
### 4.6. Mann–Kendall trend results

The classical MK test identifies 18 statistically significant trends among the 81 province-index combinations. Seventeen are increasing and one is decreasing. The only significant decreasing trend is CDD in Şanlıurfa ($\tau=-0.2051$, $p=0.0492$). The largest concentrations of significant trends occur in Şanlıurfa (six), Siirt (five), and Adıyaman (four). Diyarbakır has one significant trend (CWD), and Şırnak has two (PRCPTOT and R1mm). No classical MK-significant trend is detected in Batman, Gaziantep, Kilis, or Mardin.

| Province | Significant MK trends | Increasing | Decreasing |
|---|---:|---:|---:|
| Adıyaman | 4 | 4 | 0 |
| Batman | 0 | 0 | 0 |
| Diyarbakır | 1 | 1 | 0 |
| Gaziantep | 0 | 0 | 0 |
| Kilis | 0 | 0 | 0 |
| Mardin | 0 | 0 | 0 |
| Şanlıurfa | 6 | 5 | 1 |
| Siirt | 5 | 5 | 0 |
| Şırnak | 2 | 2 | 0 |
| **Total** | **18** | **17** | **1** |

The significant results are not evenly distributed among the provinces. Şanlıurfa and Siirt account for a substantial proportion of the detected monotonic changes. This spatial concentration suggests that regional precipitation change cannot be adequately represented by a single regional trend coefficient.

The predominance of positive significant trends is consistent with increases in several precipitation-frequency and intensity indicators. Nevertheless, the presence of non-significant results in other provinces indicates that the evidence for monotonic change remains spatially heterogeneous.

### 4.7. Autocorrelation sensitivity: Hamed–Rao modified MK

The Hamed–Rao modified Mann–Kendall procedure identifies 22 statistically significant province-index series, compared with 18 detected by the classical MK test. Thus, four additional series become statistically significant after the modified variance assessment.

The additional significant results are:

| Province | Index | Interpretation |
|---|---|---|
| Batman | RX5day | Increase in maximum five-day precipitation accumulation |
| Şırnak | R10mm | Increase in the frequency of heavy precipitation days |
| Şırnak | RX1day | Increase in annual maximum one-day precipitation |
| Şırnak | RX5day | Increase in annual maximum five-day precipitation |

No classical MK-significant series loses significance in the Hamed–Rao results. The increase from 18 to 22 significant series should therefore be interpreted as a difference in statistical inference between the two procedures, not as independent evidence that the physical precipitation regime changed during the study period.

The modified test is particularly relevant where serial dependence may influence the variance of the trend statistic. The comparison demonstrates that the statistical treatment of autocorrelation can affect the identification of significant trends, particularly for extreme precipitation indices.

### 4.8. Sen's slope: magnitude and confidence intervals

Sen's slope provides an estimate of the magnitude of monotonic change. Unlike the MK test, which evaluates the statistical evidence for a monotonic tendency, Sen's estimator quantifies the rate of change in the original measurement unit.

The most pronounced significant positive PRCPTOT slopes are observed in Siirt (+33.21 mm decade⁻¹), Şırnak (+32.63 mm decade⁻¹), and Şanlıurfa (+23.51 mm decade⁻¹). These results indicate that the increase in annual wet-day precipitation totals is not spatially uniform.

For precipitation frequency and intensity, the strongest positive slopes are also concentrated in Siirt, Şanlıurfa, and Adıyaman.

| Index | Province | Sen's slope per decade | Unit |
|---|---|---:|---|
| PRCPTOT | Siirt | +33.205 | mm decade⁻¹ |
| PRCPTOT | Şırnak | +32.627 | mm decade⁻¹ |
| PRCPTOT | Şanlıurfa | +23.509 | mm decade⁻¹ |
| RX5day | Siirt | +5.416 | mm decade⁻¹ |
| RX5day | Şanlıurfa | +5.279 | mm decade⁻¹ |
| RX5day | Adıyaman | +4.452 | mm decade⁻¹ |
| R10mm | Siirt | +1.736 | days decade⁻¹ |
| R10mm | Şanlıurfa | +1.319 | days decade⁻¹ |
| R10mm | Adıyaman | +0.909 | days decade⁻¹ |
| SDII | Şanlıurfa | +0.425 | mm day⁻¹ decade⁻¹ |
| SDII | Siirt | +0.362 | mm day⁻¹ decade⁻¹ |
| SDII | Adıyaman | +0.325 | mm day⁻¹ decade⁻¹ |
| CDD | Şanlıurfa | -8.516 | days decade⁻¹ |

The strongest significant negative Sen's slope is detected for CDD in Şanlıurfa (-8.516 days decade⁻¹). This decrease is consistent with the negative MK trend for the same index and province. It indicates a reduction in the annual maximum consecutive dry-spell duration over the analyzed period.

The positive slopes in RX5day and SDII indicate that changes are not limited to annual precipitation totals. The magnitude of multi-day precipitation extremes and the mean precipitation amount per wet day also show upward tendencies in several provinces. However, a positive slope should not automatically be interpreted as a statistically significant trend unless the corresponding test result supports that interpretation.

#### PRCPTOT Sen's slope and 95% confidence intervals

The Sen's slope estimates and their confidence intervals provide complementary information about the direction and uncertainty of the estimated trend. The detailed province-index results are retained in the Stage 8 output files and summarized in Appendix A.

The confidence interval should be interpreted in the same measurement unit as the annual Sen's slope unless explicitly converted. Where the slope is expressed per decade, the corresponding confidence limits must also be multiplied by ten to maintain unit consistency.

### 4.9. Pettitt change-point analysis

Pettitt's test identifies 19 statistically significant change points among the province-index series. Eighteen indicate upward shifts, while one indicates a downward shift. The only detected downward change is associated with CDD in Şanlıurfa, with a change point in 1998 and a reported post-change difference of -22.39%.

The significant change points are concentrated in two broad periods: approximately 1997–2000 and 2010–2013. This clustering suggests that several precipitation indices experienced distributional shifts during these intervals. However, the detected change-point years should not be interpreted as proof of a common regional event or a single causal mechanism.

The province-level results are summarized below.

| Province | Index | Change-point year | p-value | Post-change difference (%) |
|---|---|---:|---:|---:|
| Adıyaman | R20mm | 2010 | 0.00824 | +213.51 |
| Adıyaman | SDII | 2013 | 0.00252 | +25.81 |
| Adıyaman | RX5day | 2011 | 0.00888 | +43.24 |
| Batman | R1mm | 2000 | 0.00682 | +17.96 |
| Diyarbakır | CWD | 1997 | 0.00444 | +42.49 |
| Şanlıurfa | R10mm | 1995 | 0.00204 | +102.78 |
| Şanlıurfa | R20mm | 2011 | 0.00033 | +328.57 |
| Şanlıurfa | SDII | 2010 | 0.00082 | +26.05 |
| Şanlıurfa | RX1day | 2011 | 0.00708 | +41.72 |
| Şanlıurfa | RX5day | 2011 | 0.04057 | +42.85 |
| Şanlıurfa | CDD | 1998 | 0.04459 | -22.39 |
| Siirt | PRCPTOT | 1999 | 0.00196 | +32.18 |
| Siirt | R10mm | 1997 | 0.00050 | +90.62 |
| Siirt | R20mm | 1997 | 0.00957 | +151.53 |
| Siirt | SDII | 1997 | 0.00002 | +27.78 |
| Siirt | RX5day | 1997 | 0.01958 | +45.51 |
| Şırnak | PRCPTOT | 2000 | 0.00117 | +30.82 |
| Şırnak | R1mm | 2000 | 0.00075 | +19.90 |
| Şırnak | R10mm | 2000 | 0.04321 | +43.72 |

The strongest relative upward shift is observed in Şanlıurfa R20mm (+328.57%), with a change point in 2011. This result indicates a substantial difference between the pre- and post-change distributions of very heavy precipitation-day frequency. Siirt also shows notable shifts in R10mm (+90.62%) and R20mm (+151.53%) around 1997.

The results for Adıyaman show upward shifts in R20mm, SDII, and RX5day during 2010–2013. In Şırnak, PRCPTOT, R1mm, and R10mm show upward shifts around 2000. These findings provide evidence of changes in multiple dimensions of precipitation behavior, although the timing and magnitude differ among provinces.

### 4.10. Integrated interpretation of trends and change points

The combined interpretation of the MK, Hamed–Rao, Sen's slope, and Pettitt results reveals three important characteristics of precipitation change in Southeastern Türkiye.

First, several provinces show evidence of increasing precipitation totals and precipitation extremes. The positive PRCPTOT slopes in Siirt, Şırnak, and Şanlıurfa are accompanied by increases in selected heavy precipitation and intensity indices. This indicates that changes in annual precipitation totals may occur alongside changes in the characteristics of individual precipitation events.

Second, the detected trends and change points are spatially heterogeneous. The strongest concentration of statistically significant trends occurs in Şanlıurfa, Siirt, and Adıyaman, whereas several other provinces have no significant classical MK trends. This spatial contrast cautions against interpreting the regional mean slope as representative of every province.

Third, monotonic trends and abrupt change points describe different aspects of temporal behavior. A significant MK result indicates evidence of a monotonic tendency over the full record, whereas Pettitt's test identifies a possible distributional shift at a particular point in time. Their combined use provides a more complete description of temporal variability than either test alone.

---

## 5. Figure Gallery and Figure-by-Figure Interpretation

The figures generated during the analysis are organized in the `grafiks/` directory. The figure gallery is intended to provide visual support for the statistical results and to allow readers to inspect the temporal evolution, spatial contrasts, seasonal structure, and detected changes in precipitation indices.

All image paths below are relative to the repository root. The image files should retain the exact filenames used in the analysis output.

### 5.1. Annual precipitation-index time series

The annual time-series figures show the temporal evolution of the nine precipitation indices over the 1981–2025 period. They provide a visual assessment of interannual variability, unusually wet or dry years, and the direction of long-term tendencies.

#### Figure 1. Annual precipitation total (PRCPTOT)

![Annual precipitation total](grafiks/01_PRCPTOТ_Annual_Time_Series.png)

The annual PRCPTOT series illustrates substantial year-to-year variability in precipitation totals. The regional mean of 432.44 mm yr⁻¹ provides a reference level for evaluating wet and dry years. The positive regional linear tendency (+17.73 mm decade⁻¹) is consistent with the upward direction observed in several province-level series. Nevertheless, the temporal fluctuations indicate that the long-term tendency is superimposed on considerable interannual variability.

#### Figure 2. Wet-day frequency (R1mm)

![Wet-day frequency](grafiks/02_R1mm_Annual_Time_Series.png)

R1mm represents the annual number of days receiving at least 1 mm of precipitation. The regional mean is 70.57 days yr⁻¹, and the fitted regional linear tendency is +0.79 days decade⁻¹. Changes in R1mm provide information about the frequency of precipitation occurrence and should be interpreted together with PRCPTOT and SDII. An increase in annual precipitation may reflect more wet days, higher event intensity, or a combination of both.

#### Figure 3. Heavy precipitation days (R10mm)

![Heavy precipitation days](grafiks/03_R10mm_Annual_Time_Series.png)

R10mm measures the annual frequency of days with precipitation of at least 10 mm. Its regional mean is 11.64 days yr⁻¹, with a positive regional linear tendency of +0.81 days decade⁻¹. The series is relevant for evaluating changes in the frequency of relatively high daily precipitation amounts. The province-level results indicate that significant increases are concentrated in selected locations rather than occurring uniformly across the study area.

#### Figure 4. Very heavy precipitation days (R20mm)

![Very heavy precipitation days](grafiks/04_R20mm_Annual_Time_Series.png)

R20mm represents the number of days with precipitation of at least 20 mm. The regional mean is 2.27 days yr⁻¹. Although the average number of such days is relatively small, changes in this index may be important for understanding the occurrence of high-precipitation events. The significant Pettitt shifts detected in Adıyaman, Şanlıurfa, and Siirt indicate that the distribution of very heavy precipitation frequency changed in these provinces during the study period.

#### Figure 5. Simple daily intensity index (SDII)

![Simple daily intensity index](grafiks/05_SDII_Annual_Time_Series.png)

SDII expresses the mean precipitation amount per wet day. Its regional mean is 6.09 mm day⁻¹, and its regional linear tendency is +0.17 mm day⁻¹ decade⁻¹. An increase in SDII indicates that precipitation amounts per wet day may be increasing, although this index should be interpreted alongside the frequency of wet days. Significant upward changes were detected in Adıyaman, Şanlıurfa, and Siirt.

#### Figure 6. Maximum one-day precipitation (RX1day)

![Maximum one-day precipitation](grafiks/06_RX1day_Annual_Time_Series.png)

RX1day represents the largest daily precipitation amount recorded within each year. The regional mean is 29.92 mm, and the regional linear tendency is +1.09 mm decade⁻¹. This index is particularly relevant for describing short-duration precipitation extremes. The Hamed–Rao results identify an additional significant RX1day trend in Şırnak, demonstrating the importance of evaluating autocorrelation-adjusted trend significance.

#### Figure 7. Maximum consecutive five-day precipitation (RX5day)

![Maximum five-day precipitation](grafiks/07_RX5day_Annual_Time_Series.png)

RX5day describes the maximum precipitation accumulated over five consecutive days in each year. The regional mean is 55.17 mm, and the regional linear tendency is +3.11 mm decade⁻¹. Its positive regional tendency and the significant province-level results indicate that multi-day precipitation accumulation deserves particular attention in the assessment of hydroclimatic extremes.

#### Figure 8. Maximum consecutive dry days (CDD)

![Maximum consecutive dry days](grafiks/08_CDD_Annual_Time_Series.png)

CDD represents the longest annual sequence of days with precipitation below 1 mm. The regional mean is 89.93 days, and the regional linear tendency is -1.90 days decade⁻¹. The significant decreasing trend detected in Şanlıurfa is consistent with its negative Sen's slope estimate. However, the regional tendency should not be interpreted as evidence that dry-spell duration has decreased significantly in every province.

#### Figure 9. Maximum consecutive wet days (CWD)

![Maximum consecutive wet days](grafiks/09_CWD_Annual_Time_Series.png)

CWD represents the longest annual sequence of wet days. Its regional mean is 7.00 days, with a small positive regional linear tendency of +0.19 days decade⁻¹. The significant increasing trend detected in Diyarbakır indicates a local change in wet-spell persistence. The spatial differences demonstrate that the temporal organization of precipitation events varies among provinces.

### 5.2. Spatial comparison, anomalies, and seasonal distributions

The following figures compare the nine provinces and show the distribution of precipitation indices across the study period.

#### Figure 10. Provincial comparison of annual precipitation totals

![Provincial precipitation comparison](grafiks/10_PRCPTOТ_Province_Comparison.png)

The provincial comparison highlights the contrast between the relatively high mean annual precipitation totals in Batman, Kilis, and Siirt and the lower mean in Şanlıurfa. This spatial structure is consistent with the descriptive statistics presented in Table 3. The differences in annual precipitation totals also provide a basis for interpreting the spatial distribution of precipitation frequency and intensity.

#### Figure 11. Annual precipitation anomalies

![Annual precipitation anomalies](grafiks/11_PRCPTOТ_Annual_Anomalies.png)

Annual anomalies show departures from the reference climatological mean. Positive anomalies represent years with precipitation above the reference mean, whereas negative anomalies indicate below-average conditions. The anomaly series emphasizes the magnitude and temporal clustering of wet and dry years, complementing the absolute precipitation totals.

#### Figure 12. Five-year moving averages

![Five-year moving averages](grafiks/12_PRCPTOТ_5_Year_Rolling_Mean.png)

The five-year moving average reduces the influence of individual-year fluctuations and provides a smoothed representation of multi-year variability. It is useful for identifying periods of relatively persistent wet or dry conditions. The moving average is descriptive and does not replace formal trend or change-point tests.

#### Figure 13. Seasonal precipitation distribution

![Seasonal precipitation distribution](grafiks/13_Seasonal_PRCPTOТ_Distribution.png)

The seasonal distribution confirms the dominance of winter and spring precipitation. Winter accounts for a mean provincial share of 42.26%, while spring contributes 33.77%. Summer contributes only 2.82%, indicating a strongly seasonal precipitation regime. This distribution is consistent with the long summer dry spells observed in the seasonal CDD results.

#### Figure 14. Seasonal precipitation indices

![Seasonal precipitation indices](grafiks/14_Seasonal_Precipitation_Indices.png)

The seasonal index comparison demonstrates that heavy precipitation frequency and maximum one-day precipitation are concentrated mainly in winter. Summer is characterized by very low precipitation totals and long dry spells. These characteristics underline the importance of considering seasonality when assessing precipitation extremes and water availability.

### 5.3. Trend, slope, and change-point diagnostics

Trend and change-point figures provide a visual summary of the statistical procedures used to evaluate long-term tendencies and possible distributional shifts.

#### Figure 15. Mann–Kendall trend results

![Mann-Kendall trend results](grafiks/15_MK_Trend_Significance.png)

The Mann–Kendall results show that statistically significant monotonic trends are concentrated in a subset of province-index combinations. The predominance of positive significant trends indicates an overall tendency toward increasing values in several precipitation indices. The significant negative result for Şanlıurfa CDD is an important exception.

#### Figure 16. Sen's slope estimates

![Sen slope estimates](grafiks/16_Sen_Slope_Estimates.png)

Sen's slope estimates quantify the magnitude of the detected tendencies. The largest positive PRCPTOT slopes occur in Siirt and Şırnak, while the strongest negative CDD slope occurs in Şanlıurfa. The figure should be interpreted in conjunction with the MK significance results because slope magnitude and statistical significance describe different properties of the series.

#### Figure 17. Pettitt change-point results

![Pettitt change-point results](grafiks/17_Pettitt_Change_Points.png)

The Pettitt results identify potential distributional shifts in several precipitation indices. The concentration of change points around 1997–2000 and 2010–2013 is a notable feature of the analysis. These detected years indicate statistical shifts in the corresponding series and should not be interpreted as direct evidence of a particular physical forcing.

### 5.4. Province-specific annual time series

The province-specific figures provide a more detailed view of temporal variability and allow regional averages to be compared with local precipitation behavior.

#### Figure 18. Adıyaman precipitation characteristics

![Adıyaman precipitation characteristics](grafiks/18_Adiyaman_Annual_Indices.png)

The Adıyaman series show significant upward tendencies in four precipitation indices. The detected Pettitt shifts in R20mm, SDII, and RX5day indicate changes in the distribution of very heavy precipitation frequency and precipitation intensity-related characteristics. These findings suggest that the evolution of precipitation in Adıyaman cannot be described solely through annual precipitation totals.

#### Figure 19. Batman precipitation characteristics

![Batman precipitation characteristics](grafiks/19_Batman_Annual_Indices.png)

Batman has the highest long-term mean PRCPTOT among the nine provinces. The classical MK test does not identify a significant monotonic trend in its 81-series assessment, but the Hamed–Rao procedure identifies a significant RX5day tendency. Pettitt's test also detects a change point in R1mm in 2000. These results illustrate the distinction between monotonic trend detection and the identification of a distributional shift.

#### Figure 20. Diyarbakır precipitation characteristics

![Diyarbakır precipitation characteristics](grafiks/20_Diyarbakir_Annual_Indices.png)

Diyarbakır has a mean annual PRCPTOT of 468.14 mm. The classical MK analysis identifies a significant increasing CWD trend, while Pettitt's test detects an upward change in CWD in 1997. This combination indicates a change in wet-spell persistence, although it does not establish the underlying physical mechanism.

#### Figure 21. Gaziantep precipitation characteristics

![Gaziantep precipitation characteristics](grafiks/21_Gaziantep_Annual_Indices.png)

Gaziantep has a mean annual PRCPTOT of 427.58 mm and a comparatively high PRCPTOT coefficient of variation (29.33%). The classical MK analysis does not identify a statistically significant monotonic trend among the nine indices. Its high interannual variability nevertheless indicates that annual precipitation totals fluctuate substantially around the long-term mean.

#### Figure 22. Kilis precipitation characteristics

![Kilis precipitation characteristics](grafiks/22_Kilis_Annual_Indices.png)

Kilis has a mean annual PRCPTOT of 484.78 mm and the highest observed RX1day value in the study area, 139.86 mm in 2020. Its RX1day coefficient of variation is also relatively high. These results highlight the importance of distinguishing long-term average conditions from individual extreme precipitation events.

#### Figure 23. Mardin precipitation characteristics

![Mardin precipitation characteristics](grafiks/23_Mardin_Annual_Indices.png)

Mardin has a mean annual PRCPTOT of 389.14 mm and a mean CDD of 110.27 days. The long dry-spell duration is consistent with its relatively dry precipitation regime. The classical MK analysis does not identify a significant monotonic trend among the evaluated indices, although the descriptive statistics indicate substantial temporal variability.

#### Figure 24. Şanlıurfa precipitation characteristics

![Şanlıurfa precipitation characteristics](grafiks/24_Sanliurfa_Annual_Indices.png)

Şanlıurfa has the lowest mean annual PRCPTOT (341.85 mm), the highest mean CDD (113.98 days), and the highest PRCPTOT coefficient of variation (35.55%). Six classical MK-significant trends are detected in this province, including the only significant decreasing CDD trend. Pettitt's test also identifies several change points in precipitation frequency and intensity indices, particularly around 2010–2011.

#### Figure 25. Siirt precipitation characteristics

![Siirt precipitation characteristics](grafiks/25_Siirt_Annual_Indices.png)

Siirt has a mean annual PRCPTOT of 480.74 mm and the strongest significant positive PRCPTOT Sen's slope (+33.205 mm decade⁻¹). Several precipitation indices show significant trends and change points around 1997–1999. The combination of increasing annual totals, heavy precipitation frequency, and intensity-related indicators makes Siirt one of the provinces with the clearest evidence of changing precipitation characteristics.

#### Figure 26. Şırnak precipitation characteristics

![Şırnak precipitation characteristics](grafiks/26_Sirnak_Annual_Indices.png)

Şırnak has a mean annual PRCPTOT of 412.61 mm and a relatively high mean RX1day of 33.56 mm. Significant positive PRCPTOT and R1mm trends are detected by the classical MK test. The Hamed–Rao results additionally identify significant changes in R10mm, RX1day, and RX5day. Pettitt's test detects upward shifts in PRCPTOT and precipitation-frequency indices around 2000.

### 5.5. Seasonal time series

The seasonal figures illustrate how precipitation characteristics vary across winter, spring, summer, and autumn. They are particularly important for understanding the concentration of precipitation in the cool season and the persistence of dry conditions during summer.

#### Figure 27. Winter precipitation characteristics

![Winter precipitation characteristics](grafiks/27_Winter_Precipitation_Characteristics.png)

Winter is the dominant precipitation season across all nine provinces. Its mean seasonal precipitation total is 183.30 mm, and the mean provincial share is 42.26%. The high winter R10mm and RX1day values indicate that heavy precipitation events and maximum daily accumulations are concentrated primarily in this season.

#### Figure 28. Spring precipitation characteristics

![Spring precipitation characteristics](grafiks/28_Spring_Precipitation_Characteristics.png)

Spring contributes a mean of 146.44 mm to seasonal precipitation and accounts for 33.77% of the mean provincial precipitation share. The relative importance of spring is particularly high in Siirt, Şırnak, Batman, and Diyarbakır. This indicates that the seasonal precipitation regime is not identical across the nine provinces.

#### Figure 29. Summer precipitation characteristics

![Summer precipitation characteristics](grafiks/29_Summer_Precipitation_Characteristics.png)

Summer is the driest season, with a mean seasonal precipitation total of 12.21 mm and a mean provincial share of 2.82%. The mean summer CDD is 66.56 days. Şanlıurfa and Mardin have the longest summer dry spells, while Kilis has the shortest among the nine provinces. These results illustrate the strong seasonal concentration of precipitation and the persistence of summer dryness.

#### Figure 30. Autumn precipitation characteristics

![Autumn precipitation characteristics](grafiks/30_Autumn_Precipitation_Characteristics.png)

Autumn contributes a mean seasonal precipitation total of 88.62 mm and a mean provincial share of 21.15%. It represents a transition from the dry summer period toward the wetter winter season. The autumn precipitation contribution varies among provinces, with Kilis showing the highest mean seasonal total in the supplied results.

#### Figures 31–46. Additional diagnostic and province-level figures

The remaining figures in the `grafiks/` directory provide supplementary views of annual variability, province-level differences, seasonal distributions, trend estimates, and change-point diagnostics. They should be retained in the repository and linked using their exact filenames.

The figure set is designed to support the numerical results rather than replace them. Interpretation should therefore be based on the combination of the plotted series, descriptive statistics, formal trend tests, slope estimates, and change-point results.

---

## 6. Discussion

### 6.1. Regional increase in precipitation totals and spatial concentration

The regional mean PRCPTOT and its positive linear tendency suggest an upward direction in annual wet-day precipitation totals over the study period. However, the provincial analysis demonstrates that this regional tendency is not spatially uniform. Significant increases are concentrated in Şanlıurfa, Siirt, and Şırnak, while several other provinces do not show statistically significant monotonic trends.

The contrast between the relatively high mean precipitation totals in Batman, Kilis, and Siirt and the lower mean in Şanlıurfa indicates that the regional precipitation regime is characterized by substantial spatial heterogeneity. This heterogeneity is also reflected in the variability statistics, particularly the high PRCPTOT coefficient of variation in Şanlıurfa.

### 6.2. Increasing heavy precipitation characteristics

The positive regional linear tendencies in R10mm, R20mm, SDII, RX1day, and RX5day indicate that several precipitation-frequency and intensity indicators have upward regional tendencies. The provincial results provide additional evidence of increases in selected indices, particularly in Siirt, Şanlıurfa, Adıyaman, and Şırnak.

The increase in RX5day is especially relevant because multi-day precipitation accumulations can contribute to hydrological responses that differ from those associated with isolated daily events. Nevertheless, the statistical results alone do not establish changes in flood occurrence or impacts. Such conclusions would require hydrological observations and an assessment of exposure and vulnerability.

### 6.3. Dry-spell persistence and hydroclimatic stress

The regional mean CDD is 89.93 days, demonstrating the importance of prolonged dry intervals in the regional precipitation regime. Şanlıurfa and Mardin have particularly high mean CDD values, indicating longer annual maximum dry spells than most of the other provinces.

The significant decreasing CDD trend in Şanlıurfa is an important result because it occurs alongside significant increases in several precipitation-frequency and intensity indices. This combination suggests a change in the temporal organization of precipitation events. However, the result should not be interpreted as a general reduction in drought risk, because meteorological drought also depends on precipitation deficits over different accumulation periods, atmospheric evaporative demand, and other hydroclimatic factors.

### 6.4. Seasonal concentration

The seasonal analysis confirms that winter and spring dominate precipitation totals across the study area. Summer precipitation is very limited, and summer dry spells are substantially longer than those in the other seasons.

This seasonal concentration has implications for the timing of water availability and the interpretation of annual precipitation statistics. Annual totals may conceal important seasonal changes, particularly if precipitation becomes more concentrated within a limited part of the year. The province-level seasonal differences further indicate that regional water-management assessments should account for local precipitation regimes.

### 6.5. Abrupt shifts and gradual trends

The combined MK and Pettitt results show that precipitation changes may involve both gradual tendencies and abrupt distributional shifts. The detected change points cluster around 1997–2000 and 2010–2013, although the specific indices and provinces differ.

The results should not be interpreted as evidence of a single regional change event. Pettitt's test identifies statistical differences between periods but does not determine the physical cause of those differences. Additional investigation using atmospheric circulation indices, reanalysis data, station metadata, and independent precipitation products would be necessary to evaluate potential mechanisms.

---

## 7. Limitations and Reproducibility Considerations

Several limitations should be considered when interpreting the findings.

1. **Data provenance:** The supplied result exports do not identify the original precipitation dataset, station network, or gridded product. The exact data source and retrieval procedure should be documented.

2. **Spatial aggregation:** The method used to obtain province-level precipitation series is not specified in the supplied outputs. The spatial aggregation procedure and its representativeness should be described.

3. **Daily quality control:** The original daily precipitation series and a complete quality-control report are not included in the result exports. Missing-day treatment, outlier screening, and homogeneity assessment should be documented.

4. **Seasonal accounting:** The mean seasonal PRCPTOT values sum to approximately 430.57 mm, whereas the regional annual mean PRCPTOT is approximately 432.44 mm. The difference should be checked against the seasonal allocation procedure and year-boundary definitions. It has not been corrected by imposing an unsupported adjustment.

5. **Autocorrelation:** The Hamed–Rao modified MK test was used as a sensitivity assessment. The results demonstrate that statistical significance can differ between classical and modified procedures.

6. **Change-point interpretation:** Pettitt's test identifies statistical shifts but does not attribute them to a specific climatic or non-climatic driver.

7. **Causal attribution:** The analysis is descriptive and statistical. It does not establish causal relationships between precipitation changes and anthropogenic climate change, atmospheric circulation, land-use change, or other potential drivers.

8. **Hydrological implications:** Precipitation indices alone cannot quantify flood risk, runoff response, groundwater recharge, or agricultural impacts. Such assessments require additional hydrological, environmental, and socioeconomic datasets.

For full reproducibility, the repository should include the original daily input data where licensing permits, the complete R scripts, package versions, data-processing decisions, and a description of the spatial aggregation procedure.

---

## 8. Conclusions

This study evaluated the frequency, intensity, persistence, seasonal distribution, and temporal changes of daily precipitation in nine provinces of Southeastern Türkiye during 1981–2025.

The principal findings are summarized as follows:

1. The regional mean annual PRCPTOT was 432.44 mm, with a positive regional linear tendency of +17.73 mm decade⁻¹.

2. Batman, Kilis, and Siirt had the highest mean annual precipitation totals, whereas Şanlıurfa had the lowest mean and the longest mean annual maximum dry spell.

3. Winter and spring dominated the seasonal precipitation regime, accounting for mean provincial shares of 42.26% and 33.77%, respectively. Summer contributed only 2.82%.

4. Classical Mann–Kendall testing identified 18 significant trends among 81 province-index series, including 17 increasing trends and one decreasing trend.

5. Hamed–Rao modified testing identified 22 significant series, indicating that autocorrelation treatment affected the statistical assessment of selected precipitation indices.

6. Sen's slope estimates showed the strongest significant PRCPTOT increases in Siirt (+33.205 mm decade⁻¹), Şırnak (+32.627 mm decade⁻¹), and Şanlıurfa (+23.509 mm decade⁻¹).

7. Pettitt's test identified 19 significant change points, 18 upward and one downward, with many shifts concentrated around 1997–2000 and 2010–2013.

8. The combined results demonstrate that precipitation change in Southeastern Türkiye is spatially heterogeneous and involves changes in annual totals, precipitation frequency, event intensity, and dry- and wet-spell characteristics.

Overall, the findings emphasize the importance of evaluating precipitation frequency, intensity, extremes, and persistence together rather than relying exclusively on annual precipitation totals. The study provides a statistical baseline for further hydroclimatic research in Southeastern Türkiye. Future work should incorporate verified data provenance, independent precipitation products, atmospheric circulation information, and hydrological observations to investigate the mechanisms and potential impacts of the detected changes.

---

## 9. Data and Results Files

The repository contains the processed statistical outputs and graphical results used in this study.

### 9.1. Repository structure

```text
Repository/
│
├── README.md
│
├── excel/
│   ├── Annual precipitation indices
│   ├── Seasonal precipitation indices
│   ├── Descriptive statistics
│   ├── Mann–Kendall results
│   ├── Hamed–Rao modified Mann–Kendall results
│   ├── Sen's slope estimates
│   ├── Pettitt change-point results
│   └── Annual anomalies and rolling statistics
│
└── grafiks/
    ├── Annual precipitation-index time series
    ├── Province-level comparisons
    ├── Seasonal precipitation figures
    ├── Trend and slope diagnostics
    ├── Change-point visualizations
    └── Province-specific figures
