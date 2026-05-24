# accuracy_measures.R
# Purpose: Define the accuracy measure calculation function used across all methods.
# This function computes Bias, MAD, MSE, MAPE, RSFE and Tracking Signal
# for a given set of actual and forecast values.

# actual       = vector of actual observed values
# forecast_val = vector of fitted or one-step-ahead forecast values
# method_name  = character string label for the method

calc_accuracy <- function(actual, forecast_val, method_name) {
  errors <- actual - forecast_val
  n      <- length(errors)

  bias    <- mean(errors)
  mad     <- mean(abs(errors))
  mse     <- mean(errors^2)
  mape    <- mean(abs(errors / actual) * 100)
  rsfe    <- sum(errors)
  ts_val  <- rsfe / mad

  data.frame(
    Method          = method_name,
    Bias            = round(bias, 4),
    MAD             = round(mad, 4),
    MSE             = round(mse, 4),
    MAPE            = round(mape, 4),
    RSFE            = round(rsfe, 4),
    Tracking_Signal = round(ts_val, 4),
    stringsAsFactors = FALSE
  )
}
