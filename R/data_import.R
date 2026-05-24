# data_import.R
# Purpose: Access the TÜİK Industrial Production Index data directly
# using the tuikr package and httr. No manual download is performed.
# This script is sourced by the main notebook but can also be run independently.

library(tuikr)
library(httr)
library(readxl)
library(tidyverse)
library(zoo)

# Get the full table catalog for Theme 9 (Short-Term Economic Indicators)
tables9 <- statistical_tables(9)

# Keep only the istab rows because SDMX dataflow endpoints return HTTP 401
tables9_istab <- tables9 |>
  filter(node_type == "istab")

# The Industrial Production Index table is the 24th istab row in Theme 9
ipi_table <- tables9_istab |> slice(24)

# Extract the URL programmatically from tuikr
ipi_url <- ipi_table$table_url

# Download using browser-style headers required by the TÜİK portal
response_ipi <- GET(
  ipi_url,
  add_headers(
    `User-Agent` = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36",
    `Accept`     = "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
    `Referer`    = "https://data.tuik.gov.tr/"
  )
)

# Write to a temporary file and read into R
# This temp file is never saved to the repository
tmp_ipi  <- tempfile(fileext = ".xls")
writeBin(content(response_ipi, "raw"), tmp_ipi)
df_raw   <- read_excel(tmp_ipi, sheet = 1, col_names = FALSE)

# Clean the raw Excel output
# Column 1 = year (only first month row has the year value)
# Column 2 = month number (01 to 12)
# Column 3 = Total Industry Index (Unadjusted)
# Rows 1 to 7 are header rows and must be skipped
ipi_clean <- df_raw |>
  select(year_col = 1, month_col = 2, index_col = 3) |>
  slice(8:n()) |>
  mutate(
    year_col  = na.locf(as.character(year_col), na.rm = FALSE),
    index_col = as.numeric(index_col)
  ) |>
  filter(!is.na(month_col), !is.na(index_col)) |>
  mutate(
    date = as.Date(paste(year_col, str_pad(month_col, 2, pad = "0"), "01", sep = "-"))
  ) |>
  filter(!is.na(date)) |>
  select(date, ipi = index_col) |>
  arrange(date)

# Convert to ts object for use in forecasting methods
ipi_ts <- ts(ipi_clean$ipi, start = c(2005, 1), frequency = 12)

cat("Data loaded successfully.\n")
cat("Observations:", nrow(ipi_clean), "\n")
cat("From:", as.character(min(ipi_clean$date)), "\n")
cat("To:", as.character(max(ipi_clean$date)), "\n")
