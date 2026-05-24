# plots.R
# Purpose: Generate and save all required actual vs forecast plots.
# This script assumes all forecasting method results are already computed.
# All plots are saved to outputs/figures/ as PNG files.

library(ggplot2)
library(forecast)

# Create the output folder if it does not exist yet
dir.create("outputs/figures", recursive = TRUE, showWarnings = FALSE)

# Helper function to create a standard actual vs forecast plot
plot_forecast <- function(dates, actual, forecast_vals, method_label,
                          colour_forecast, filename) {
  df <- data.frame(date = dates, actual = actual, forecast = forecast_vals)

  p <- ggplot(df, aes(x = date)) +
    geom_line(aes(y = actual, colour = "Actual"), linewidth = 0.8) +
    geom_line(aes(y = forecast, colour = method_label), linewidth = 0.7, linetype = "dashed") +
    scale_colour_manual(values = c("Actual" = "steelblue", setNames(colour_forecast, method_label))) +
    labs(
      title  = paste("Actual vs", method_label, ": Industrial Production Index"),
      x      = "Date",
      y      = "Index Value (2021=100)",
      colour = NULL
    ) +
    theme_minimal() +
    theme(legend.position = "bottom")

  ggsave(file.path("outputs/figures", filename), plot = p, width = 10, height = 5, dpi = 150)
  cat("Saved:", filename, "\n")
}

# Actual series plot
autoplot(ipi_ts) +
  labs(
    title    = "Total Industry Production Index (Unadjusted, 2021=100)",
    subtitle = "Monthly data from TÜİK, January 2005 to February 2026",
    x = "Year", y = "Index Value"
  ) +
  theme_minimal()
ggsave("outputs/figures/actual_series_plot.png", width = 10, height = 5, dpi = 150)

# Naive forecast plot
valid_naive <- !is.na(fitted(naive_fit))
plot_forecast(
  ipi_clean$date[valid_naive], as.numeric(ipi_ts[valid_naive]),
  as.numeric(fitted(naive_fit)[valid_naive]),
  "Naive Forecast", "tomato", "naive_forecast_plot.png"
)

# Moving average plot
valid_ma <- !is.na(ma_values)
plot_forecast(
  ipi_clean$date[valid_ma], as.numeric(ipi_ts[valid_ma]),
  as.numeric(ma_values[valid_ma]),
  "Moving Average (w=12)", "darkorange", "moving_average_plot.png"
)

# Weighted moving average plot
valid_wma <- !is.na(wma_vals)
plot_forecast(
  ipi_clean$date[valid_wma], as.numeric(ipi_ts[valid_wma]),
  wma_vals[valid_wma],
  "WMA", "purple", "weighted_moving_average_plot.png"
)

# Exponential smoothing plot
plot_forecast(
  ipi_clean$date, as.numeric(ipi_ts), as.numeric(es_fitted),
  "Exponential Smoothing", "darkgreen", "exponential_smoothing_plot.png"
)

# Trend-adjusted ES plot
plot_forecast(
  ipi_clean$date, as.numeric(ipi_ts), as.numeric(taes_fitted),
  "TAES", "firebrick", "trend_adjusted_smoothing_plot.png"
)

# Linear trend plot
plot_forecast(
  ipi_clean$date, as.numeric(ipi_ts), lm_fitted,
  "Linear Trend", "darkviolet", "trend_projection_plot.png"
)

# Seasonal indices plot
plot_forecast(
  ipi_clean$date, as.numeric(ipi_ts), as.numeric(si_fitted),
  "Seasonal Indices", "darkcyan", "seasonal_indices_plot.png"
)

# Additive decomposition plot
autoplot(add_decomp) +
  labs(title = "Additive Decomposition: Industrial Production Index") +
  theme_minimal()
ggsave("outputs/figures/additive_decomposition_plot.png", width = 10, height = 6, dpi = 150)

# Multiplicative decomposition plot
autoplot(mult_decomp) +
  labs(title = "Multiplicative Decomposition: Industrial Production Index") +
  theme_minimal()
ggsave("outputs/figures/multiplicative_decomposition_plot.png", width = 10, height = 6, dpi = 150)

# Regression plot
plot_forecast(
  ipi_clean$date, as.numeric(ipi_ts), as.numeric(reg_fitted),
  "Regression", "chocolate", "regression_seasonal_dummy_plot.png"
)

cat("All plots saved to outputs/figures/\n")
