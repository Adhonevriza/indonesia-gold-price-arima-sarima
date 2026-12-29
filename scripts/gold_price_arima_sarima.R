# 1. LOAD PACKAGES
# install.packages(c("forecast", "tseries", "ggplot2", "lmtest", "broom"))
library(forecast)
library(tseries)  # Uji Stasioneritas (ADF)
library(ggplot2)  # visualisasi time series
library(lmtest)   # Uji Diagnostik (coeftest)
library(broom)    # merapikan output tabel

# ==============================================================================
# FASE 0: DEKLARASI DATA & SPLITTING
# ==============================================================================

print("--- DEKLARASI DATA MANUAL (72 OBSERVASI: JAN 2020 - DES 2025) ---")

# Import Data Harga Emas Aktual
data_emas <- data.frame(
  Bulan = c("Januari 2020", "Februari 2020", "Maret 2020", "April 2020", "Mei 2020", "Juni 2020", 
            "Juli 2020", "Agustus 2020", "September 2020", "Oktober 2020", "November 2020", "Desember 2020", 
            "Januari 2021", "Februari 2021", "Maret 2021", "April 2021", "Mei 2021", "Juni 2021", 
            "Juli 2021", "Agustus 2021", "September 2021", "Oktober 2021", "November 2021", "Desember 2021", 
            "Januari 2022", "Februari 2022", "Maret 2022", "April 2022", "Mei 2022", "Juni 2022", 
            "Juli 2022", "Agustus 2022", "September 2022", "Oktober 2022", "November 2022", "Desember 2022", 
            "Januari 2023", "Februari 2023", "Maret 2023", "April 2023", "Mei 2023", "Juni 2023", 
            "Juli 2023", "Agustus 2023", "September 2023", "Oktober 2023", "November 2023", "Desember 2023", 
            "Januari 2024", "Februari 2024", "Maret 2024", "April 2024", "Mei 2024", "Juni 2024", 
            "Juli 2024", "Agustus 2024", "September 2024", "Oktober 2024", "November 2024", "Desember 2024", 
            "Januari 2025", "Februari 2025", "Maret 2025", "April 2025", "Mei 2025", "Juni 2025", 
            "Juli 2025", "Agustus 2025", "September 2025", "Oktober 2025", "November 2025", "Desember 2025"),
  
  Harga = c(687884, 705910, 780109, 853142, 822414, 793165, 862046, 930233, 916890, 898042, 
            852472, 844059, 843377, 816312, 797077, 822353, 852746, 846261, 842399, 826052, 
            815292, 810317, 835218, 825248, 837451, 858349, 900223, 896651, 866751, 868726, 
            836130, 840852, 811310, 826452, 870457, 900745, 930033, 903427, 940847, 957635, 
            950500, 932807, 943647, 941297, 946636, 971939, 994943, 1013411, 1021584, 1020467, 
            1095347, 1208940, 1215232, 1224151, 1251047, 1251939, 1268115, 1350483, 1349809, 
            1363030, 1416746, 1520893, 1581406, 1742972, 1738939, 1756713, 1750985, 1764406, 
            1948971, 2164419, 2193922, 2317740)
)

# Tampilkan preview data
head(data_emas)

print("--- KONVERSI KE TIME SERIES & DATA SPLITTING ---")

# Mengubah data mentah menjadi objek time series (Mulai Jan 2020, frekuensi 12 / bulanan)
ts_emas <- ts(data_emas$Harga, start = c(2020, 1), frequency = 12)

# Sesuai kesepakatan: 52 In-Sample (Train) dan 20 Out-Sample (Test)
N_total    <- length(ts_emas)     # Total 72
h_out      <- 20                  # Jumlah data out-sample
train_data <- head(ts_emas, N_total - h_out)  # 52 data latih
test_data  <- tail(ts_emas, h_out)            # 20 data uji

print(paste("Jumlah Observasi In-Sample :", length(train_data)))
print(paste("Jumlah Observasi Out-Sample:", length(test_data)))

# Visualisasi Plot Pembagian Data
autoplot(train_data, series = "In-Sample (Train 52 Bulan)") + 
  autolayer(test_data, series = "Out-Sample (Test 20 Bulan)") + 
  labs(title = "Plot Time Series Data Harga Emas di Indonesia", 
       subtitle = "Januari 2020 - Desember 2025",
       x = "Tahun", 
       y = "Harga (IDR/Troy Ounce)") + 
  scale_color_manual(values = c("blue", "red")) +
  theme_minimal() +
  theme(legend.position = "bottom", legend.title = element_blank())

# ==============================================================================
# PEMODELAN ARIMA
# ==============================================================================
# FASE 1: IDENTIFIKASI MODEL (STASIONERITAS & PLOT ACF/PACF)
# ==============================================================================

print("--- 1. UJI STASIONERITAS VARIANS (BOX-COX) ---")
# Estimasi Nilai Lambda Box-Cox
lambda_opt <- BoxCox.lambda(train_data)
cat("Nilai Lambda Box-Cox Optimal : ", lambda_opt, "\n")

# Gunakan lambda jika jauh dari 1 (indikasi tidak stasioner varians)
lambda_use <- if (lambda_opt < 0.9 || lambda_opt > 1.1) lambda_opt else NULL
train_bc   <- if (!is.null(lambda_use)) BoxCox(train_data, lambda = lambda_use) else train_data

print("--- 2. UJI STASIONERITAS MEAN (DIFFERENCING) ---")
# Hitung Orde Differencing Non-Musiman (d)
d_opt <- ndiffs(train_bc)
cat("Orde Differencing Non-Musiman (d) :", d_opt, "\n")

# Proses Differencing
train_diff <- train_bc
if (d_opt > 0) {
  train_diff <- diff(train_diff, differences = d_opt)
}

# Uji Formal ADF Test (Diharapkan p-value < 0.05)
print(adf.test(train_diff))

print("--- 3. PLOT ACF & PACF ---")
max_lag <- min(36, floor(length(train_diff) / 4), frequency(train_diff) * 3)

par(mfrow = c(1, 2))
acf(train_diff, lag.max = max_lag, main = "ACF (Identifikasi Orde q)")
pacf(train_diff, lag.max = max_lag, main = "PACF (Identifikasi Orde p)")
par(mfrow = c(1, 1))

# Cetak Angka Lag Signifikan untuk pedoman manual
batas <- 1.96 / sqrt(length(train_diff))
cat("Lag ACF Signifikan (q): ", which(abs(acf(train_diff, plot = FALSE)$acf[-1]) > batas), "\n")
cat("Lag PACF Signifikan (p): ", which(abs(pacf(train_diff, plot = FALSE)$acf[-1]) > batas), "\n")

# ==============================================================================
# FASE 2: ESTIMASI PARAMETER & UJI DIAGNOSTIK RESIDUAL
# ==============================================================================

print("--- 1. ESTIMASI MODEL KANDIDAT & PERBANDINGAN AIC ---")
m1 <- Arima(train_data, order = c(0, d_opt, 1), lambda = lambda_use)
m2 <- Arima(train_data, order = c(1, d_opt, 0), lambda = lambda_use)
m3 <- Arima(train_data, order = c(1, d_opt, 1), lambda = lambda_use)

tabel_aic <- data.frame(
  Model = c("ARIMA(0,d,1)", "ARIMA(1,d,0)", "ARIMA(1,d,1)"),
  AIC   = c(AIC(m1), AIC(m2), AIC(m3))
)
print(tabel_aic)

# Memilih model
best_arima <- m3 

print("--- 2. UJI SIGNIFIKANSI PARAMETER ---")
# H0: Bi = 0  (Parameter tidak signifikan terhadap model)
# H1: Bi != 0 (Parameter signifikan terhadap model)
print(coeftest(best_arima))

print("--- 3. UJI DIAGNOSTIK RESIDUAL ---")
# Uji White Noise (Ljung-Box Test)
# H0: Residual White Noise (P-value > 0.05)
# H1: Residual tidak White Noise (P-value <= 0.05)
checkresiduals(best_arima)

# ==============================================================================
# FASE 3: FORECASTING & EVALUASI MODEL
# ==============================================================================

print("--- 1. FORECASTING OUT-OF-SAMPLE ---")
fc_arima  <- forecast(best_arima, h = h_out)

plot(fc_arima, main = "Validasi Peramalan ARIMA vs Data Aktual Out-Sample",
     ylab = "Harga (IDR/Troy Ounce)", xlab = "Tahun")
lines(test_data, col = "red", lwd = 2)
legend("topleft", legend = c("Prediksi (Forecast)", "Aktual (Testing)"), 
       col = c("blue", "red"), lty = 1, lwd = 2)

print("--- 2. EVALUASI AKURASI MODEL (RMSE & MAPE) ---")
acc_arima <- accuracy(fc_arima, test_data)
print(acc_arima)

# ==============================================================================
# PEMODELAN SARIMA
# ==============================================================================
# FASE 1: IDENTIFIKASI MODEL (UJI MUSIMAN & DIFFERENCING MUSIMAN)
# ==============================================================================

print("--- 1. PENERAPAN DIFFERENCING MUSIMAN (D = 1) & NON-MUSIMAN (d = 1) ---")

# Karena data emas memiliki tren dan musiman bulanan (s = 12), maka tetapkan d = 1 dan D = 1
train_sarima_diff <- diff(diff(train_bc, differences = 1), lag = 12, differences = 1)

# Uji stasioneritas setelah double differencing (Diharapkan p-value < 0.05)
print(adf.test(train_sarima_diff))

print("--- 2. PLOT ACF & PACF SARIMA ---")
max_lag_s <- 36
par(mfrow = c(1, 2))
acf(train_sarima_diff, lag.max = max_lag_s, main = "ACF SARIMA (Identifikasi q & Q)")
pacf(train_sarima_diff, lag.max = max_lag_s, main = "PACF SARIMA (Identifikasi p & P)")
par(mfrow = c(1, 1))

# ==============================================================================
# FASE 2: ESTIMASI & DIAGNOSTIK MODEL SARIMA
# ==============================================================================

print("--- 1. ESTIMASI MODEL KANDIDAT SARIMA & PERBANDINGAN AIC ---")
fit_sarima1 <- Arima(train_data, order = c(1,1,0), seasonal = list(order = c(1,1,1), period = 12), lambda = lambda_use)
fit_sarima2 <- Arima(train_data, order = c(0,1,1), seasonal = list(order = c(0,1,1), period = 12), lambda = lambda_use)
fit_sarima3 <- Arima(train_data, order = c(1,1,1), seasonal = list(order = c(1,1,1), period = 12), lambda = lambda_use)

tabel_aic_sarima <- data.frame(
  Model = c("SARIMA(1,1,0)(1,1,1)12", "SARIMA(0,1,1)(0,1,1)12", "SARIMA(1,1,1)(1,1,1)12"),
  AIC   = c(AIC(fit_sarima1), AIC(fit_sarima2), AIC(fit_sarima3))
)
print(tabel_aic_sarima)

# Memilih model
best_sarima <- fit_sarima3

print("--- 2. UJI SIGNIFIKANSI PARAMETER SARIMA ---")
print(coeftest(best_sarima))

print("--- 3. UJI DIAGNOSTIK RESIDUAL SARIMA ---")
checkresiduals(best_sarima)

# ==============================================================================
# FASE 3: FORECASTING & EVALUASI MODEL SARIMA
# ==============================================================================

print("--- 1. FORECASTING OUT-OF-SAMPLE SARIMA ---")
fc_sarima <- forecast(best_sarima, h = h_out)

plot(fc_sarima, main = "Validasi Peramalan SARIMA vs Data Aktual Out-Sample",
     ylab = "Harga (IDR/Troy Ounce)", xlab = "Tahun")
lines(test_data, col = "red", lwd = 2)
legend("topleft", legend = c("Prediksi SARIMA", "Aktual (Testing)"), 
       col = c("blue", "red"), lty = 1, lwd = 2)

print("--- 2. EVALUASI AKURASI MODEL SARIMA ---")
acc_sarima <- accuracy(fc_sarima, test_data)
print(acc_sarima)

print("--- 3. KESIMPULAN PERBANDINGAN FINAL ---")
cat("MAPE Uji ARIMA  :", acc_arima["Test set", "MAPE"], "%\n")
cat("MAPE Uji SARIMA :", acc_sarima["Test set", "MAPE"], "%\n")