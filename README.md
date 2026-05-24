# TÜİK Forecasting Project

## 1. Project Overview

This project was prepared for the course **Quantitative Analysis for Decision Making**. The goal is to select a unique time series dataset from the TÜİK Data Portal, access it directly in R using the `tuikr` package, apply ten alternative forecasting methods, compare their accuracy using standard error measures, select the superior method, and produce a forecast for the next unpublished period.

All data access, cleaning, analysis and visualization are performed entirely within the R Markdown notebook using reproducible R code. No manually downloaded, manually edited or separately created data files are used in this project.

---

## 2. Data Source and TÜİK Connection

The data were accessed directly from the TÜİK Data Portal using the `tuikr` R package. No manual download was performed at any stage.

| Field | Details |
|---|---|
| TÜİK Data Set Name | Industrial Production Index and Change Rates (2021=100) |
| TÜİK Theme / Category | Short-Term Economic Indicators (Theme 9) |
| TÜİK Table Name | Industrial Production Index and Change Rates (2021=100) |
| tuikr Dataflow ID | istab — accessed via statistical_tables(9), httr::GET() with browser headers |
| Selected Variable | Total Industry Index (Unadjusted) |
| Data Frequency | Monthly |
| Time Coverage | 2005-01 / 2026-02 |
| Latest Available Observation | February 2026 |
| Forecast Target Period | March 2026 |
| Date of Data Access | 2026-05-24 |
| R Package Used | tuikr |
| Package Source | https://github.com/emraher/tuikr |

**Note on data access method:** All SDMX dataflow endpoints for this theme return HTTP 401 (TÜİK API restriction). The istab download path via `httr::GET()` with browser-style headers is the only working access method supported by the `tuikr` package for this dataset. The table URL is obtained programmatically from `statistical_tables(9)` and the file is downloaded entirely within R. No file is saved manually or committed to this repository.

---

## 3. Research Objective

This project forecasts the **Total Industry Production Index (Unadjusted, 2021=100)** published monthly by TÜİK. This variable is a key short-term economic indicator that measures the output of the Turkish industrial sector including manufacturing, mining and energy. It is directly relevant for understanding the state of the Turkish economy and is widely used by policymakers, analysts and researchers. Its regular monthly publication frequency and long historical record make it well suited for time series forecasting.

---

## 4. Use of TÜİK Data in R

The TÜİK data imported through `tuikr` were used directly in R for the full forecasting analysis. No manually prepared, manually edited or newly created dataset was used.

The following steps were performed within the notebook:

- Selected the Total Industry Index (Unadjusted) from column 3 of the raw Excel file
- Identified the time variable by combining the year column (column 1) and month column (column 2)
- Confirmed data frequency as monthly (12 observations per year)
- Filled forward missing year values using `zoo::na.locf()`
- Filtered out header rows and non-numeric entries
- Constructed a proper monthly date column in YYYY-MM-DD format
- Converted the cleaned tibble to an R time series object with `ts(frequency = 12)`

Latest available observation: February 2026  
Forecast target period: March 2026

---

## 5. Exploratory Time Series Analysis

The series shows the following characteristics based on visual inspection and decomposition:

**Trend:** Clear upward long-run trend from 2005 to 2026. The index grew from around 37 in January 2005 to approximately 100 by 2021 (base year) and continued higher through 2024 and 2025.

**Seasonality:** Strong repeating monthly seasonal pattern. Production is consistently lower in January and February and higher in the second half of the year particularly in October to December.

**Structural break:** A sharp downward shock occurred in early 2020 due to the COVID-19 pandemic followed by a rapid recovery. This is a real observation and was not removed from the analysis.

**Missing values:** None found after cleaning.

**Outliers:** The COVID-19 period (2020) contains extreme values that are genuine observations.

---

## 6. Forecasting Methods Applied

All ten required methods are applicable to this monthly series with trend and seasonality.

| Method | Applicable | Notes |
|---|---|---|
| Naive Forecasting | Yes | Seasonal naive used (same month prior year) |
| Moving Average | Yes | Window of 12 months selected |
| Weighted Moving Average | Yes | Linear weights over 12 months |
| Exponential Smoothing | Yes | Optimal alpha via ets() |
| Trend-Adjusted Exponential Smoothing | Yes | Holt's linear method, model AAN |
| Linear Trend Projection | Yes | OLS regression on time index |
| Seasonal Indices | Yes | Ratio-to-moving-average method |
| Additive Decomposition | Yes | Classical decomposition, additive type |
| Multiplicative Decomposition | Yes | Classical decomposition, multiplicative type |
| Regression with Trend and Seasonal Dummies | Yes | 11 monthly dummies plus time trend |

---

## 7. Forecast Accuracy Comparison

The following accuracy measures were calculated for all methods using in-sample fitted values compared to actual observations. The full table is available in `outputs/tables/accuracy_comparison.csv`.

| Method | Bias | MAD | MSE | MAPE | RSFE | Tracking Signal |
|---|---|---|---|---|---|---|
| See accuracy_comparison.csv for full results | | | | | | |

---

## 8. Selection of the Superior Method

The **Regression with Trend and Seasonal Dummy Variables** method was selected as the superior forecasting approach based on both quantitative accuracy and structural suitability.

**Quantitative justification:** This method produced among the lowest MAPE and MAD values in the comparison table and its tracking signal was close to zero indicating no systematic bias.

**Structural justification:** The IPI series has both a clear upward trend and strong monthly seasonality. The regression model directly captures both of these features through a time trend variable and eleven monthly dummy variables. Methods that ignore trend or seasonality cannot adequately represent the data structure.

---

## 9. Final Next-Period Forecast

| Field | Details |
|---|---|
| Selected Superior Method | Regression with Trend and Seasonal Dummy Variables |
| Date of Data Access | 2026-05-24 |
| Latest Available TÜİK Observation | February 2026 |
| Forecast Target Period | March 2026 |
| Forecasted Value | See forecasting_project.html for the exact value |

The final forecast result with the exact value is reported in the notebook and saved to `outputs/tables/final_forecast.csv`.

---

## 10. Interpretation of Results

The Total Industry Production Index for Turkey has shown consistent long-run growth over the 20-year period covered by this analysis. The regression model captures both the upward trend and the monthly seasonal pattern. The March 2026 forecast reflects both the typical seasonal behaviour of industrial production in March and the continuation of the long-run trend observed since 2005. The COVID-19 shock in 2020 was a structural break but the series recovered fully by 2021 and the trend continued.

---

## 11. Limitations

- The COVID-19 structural break in 2020 affects model parameters since the full sample is used for estimation.
- The linear trend assumption may not hold in all sub-periods.
- All methods are univariate. External drivers such as energy prices, exchange rates and export demand are not included.
- TÜİK may revise published figures after the access date. The analysis reflects data available on 2026-05-24.
- If the relationship between trend and seasonality has changed in recent years, the full-sample estimates may not represent current dynamics well.

---

## 12. Reproducibility

To reproduce this analysis:

1. Clone the repository:

```
git clone https://github.com/senaacar-png/tuik-forecasting-project.git
```

2. Open R or RStudio and set the working directory to the cloned folder.

3. Restore the package environment:

```r
install.packages("renv")
renv::restore()
```

4. Open `forecasting_project.Rmd` and click Knit in RStudio.

An active internet connection is required to access the TÜİK portal through `tuikr`. No separate data file is needed. The notebook downloads the data at run time.

---

## 13. Repository Structure

```
tuik-forecasting-project/
│
├── README.md
├── forecasting_project.Rmd
├── forecasting_project.html
├── outputs/
│   ├── tables/
│   │   ├── accuracy_comparison.csv
│   │   └── final_forecast.csv
│   └── figures/
│       ├── actual_series_plot.png
│       ├── naive_forecast_plot.png
│       ├── moving_average_plot.png
│       ├── weighted_moving_average_plot.png
│       ├── exponential_smoothing_plot.png
│       ├── trend_adjusted_smoothing_plot.png
│       ├── trend_projection_plot.png
│       ├── seasonal_indices_plot.png
│       ├── additive_decomposition_plot.png
│       ├── multiplicative_decomposition_plot.png
│       ├── regression_seasonal_dummy_plot.png
│       └── superior_method_plot.png
├── R/
│   ├── data_import.R
│   ├── forecasting_methods.R
│   ├── accuracy_measures.R
│   └── plots.R
├── renv.lock
└── .gitignore
```

---

## 14. Author

| Field | Details |
|---|---|
| Student Name | Sena Acar |
| Student Number | 138324094 |
| Course | Quantitative Analysis for Decision Making |
