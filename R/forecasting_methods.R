# forecasting_methods.R
# Purpose: Apply all ten required forecasting methods to the IPI time series.
# This script assumes ipi_ts and ipi_clean are already loaded via data_import.R.
# Each method produces fitted values and a forecast for March 2026.

library(forecast)
source("R/accuracy_measures.R")

# Method 1: Seasonal Naive
naive_fit          <- snaive(ipi_ts)
naive_fitted       <- fitted(naive_fit)
naive_forecast_val <- forecast(naive_fit, h = 1)$mean[1]

# Method 2: Moving Average (window = 12)
window_size       <- 12
ma_values         <- stats::filter(ipi_ts, rep(1/window_size, window_size), sides = 1)
ma_forecast_val   <- mean(tail(ipi_clean$ipi, window_size))

# Method 3: Weighted Moving Average (linear weights, window = 12)
wma_window  <- 12
raw_weights <- 1:wma_window
wma_weights <- raw_weights / sum(raw_weights)
n           <- length(ipi_ts)
wma_vals    <- rep(NA, n)
for (i in (wma_window + 1):n) {
  wma_vals[i] <- sum(wma_weights * ipi_ts[(i - wma_window):(i - 1)])
}
wma_ts          <- ts(wma_vals, start = start(ipi_ts), frequency = 12)
wma_forecast_val <- sum(wma_weights * tail(ipi_clean$ipi, wma_window))

# Method 4: Simple Exponential Smoothing (optimal alpha via ets ANN)
es_fit          <- ets(ipi_ts, model = "ANN")
es_fitted       <- fitted(es_fit)
es_forecast_val <- forecast(es_fit, h = 1)$mean[1]

# Method 5: Trend-Adjusted Exponential Smoothing (Holt, model AAN)
taes_fit          <- ets(ipi_ts, model = "AAN")
taes_fitted       <- fitted(taes_fit)
taes_forecast_val <- forecast(taes_fit, h = 1)$mean[1]

# Method 6: Linear Trend Projection
t_index         <- 1:length(ipi_ts)
lm_data         <- data.frame(ipi = as.numeric(ipi_ts), t = t_index)
lm_fit          <- lm(ipi ~ t, data = lm_data)
lm_fitted       <- fitted(lm_fit)
t_next          <- length(ipi_ts) + 1
lm_forecast_val <- coef(lm_fit)[1] + coef(lm_fit)[2] * t_next

# Method 7: Seasonal Indices (ratio-to-moving-average)
ma_12           <- stats::filter(ipi_ts, rep(1/12, 12), sides = 2)
si_ratios       <- ipi_ts / ma_12
si_matrix       <- matrix(si_ratios, ncol = 12, byrow = TRUE)
si_monthly      <- colMeans(si_matrix, na.rm = TRUE)
si_normalized   <- si_monthly * (12 / sum(si_monthly))
month_index     <- cycle(ipi_ts)
seasonal_factors <- si_normalized[month_index]
ipi_deseas      <- ipi_ts / seasonal_factors
t_deseas        <- 1:length(ipi_deseas)
lm_deseas       <- lm(as.numeric(ipi_deseas) ~ t_deseas)
t_next_si       <- length(ipi_ts) + 1
trend_next_si   <- coef(lm_deseas)[1] + coef(lm_deseas)[2] * t_next_si
si_forecast_val <- trend_next_si * si_normalized[3]
trend_fitted_si <- fitted(lm_deseas)
si_fitted       <- trend_fitted_si * seasonal_factors

# Method 8: Additive Decomposition
add_decomp      <- decompose(ipi_ts, type = "additive")
add_fitted_raw  <- add_decomp$trend + add_decomp$seasonal
last_trend_add  <- tail(add_decomp$trend[!is.na(add_decomp$trend)], 1)
add_forecast_val <- last_trend_add + add_decomp$seasonal[3]

# Method 9: Multiplicative Decomposition
mult_decomp       <- decompose(ipi_ts, type = "multiplicative")
mult_fitted_raw   <- mult_decomp$trend * mult_decomp$seasonal
last_trend_mult   <- tail(mult_decomp$trend[!is.na(mult_decomp$trend)], 1)
mult_forecast_val <- last_trend_mult * mult_decomp$seasonal[3]

# Method 10: Regression with Trend and Seasonal Dummies
n_obs        <- length(ipi_ts)
t_reg        <- 1:n_obs
month_factor <- factor(cycle(ipi_ts))
dummy_matrix <- model.matrix(~ t_reg + month_factor)[, -1]
reg_data     <- data.frame(ipi = as.numeric(ipi_ts), dummy_matrix)
reg_fit      <- lm(ipi ~ ., data = reg_data)
reg_fitted   <- fitted(reg_fit)
new_data_reg <- data.frame(
  t_reg          = n_obs + 1,
  month_factor2  = 0, month_factor3  = 1, month_factor4  = 0,
  month_factor5  = 0, month_factor6  = 0, month_factor7  = 0,
  month_factor8  = 0, month_factor9  = 0, month_factor10 = 0,
  month_factor11 = 0, month_factor12 = 0
)
reg_forecast_val <- predict(reg_fit, newdata = new_data_reg)

cat("All forecasting methods computed successfully.\n")
