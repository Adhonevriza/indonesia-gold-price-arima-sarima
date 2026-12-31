# Indonesia Gold Price Forecasting (2020–2025): ARIMA vs. SARIMA

> **Academic Note:** This repository contains a 2-member university coursework project completed at the Department of Statistics, Institut Teknologi Sepuluh Nopember (ITS).

## Overview
This project constructs and compares **ARIMA** and **Seasonal ARIMA (SARIMA)** models using the Box-Jenkins methodology in R to forecast monthly domestic gold prices in Indonesia (**IDR/Troy Ounce**, January 2020 – December 2025, `n = 72` months).

## Methodology
- **Train/Test Split (Chronological):**
  - *In-sample:* 52 months (Jan 2020 – Apr 2024, ~72%)
  - *Out-of-sample:* 20 months (May 2024 – Dec 2025, ~28%)
- **Variance Stabilization:** Box-Cox transformation (`λ = -0.9999`) applied to the training series.
- **Differencing & Diagnostics:** Non-seasonal (`d = 1`) and seasonal (`d = 1, D = 1, s = 12`) differencing, Augmented Dickey-Fuller (ADF) tests, ACF/PACF inspection, within-family AIC model selection, parameter `z`-tests (`coeftest`), and Ljung-Box residual checks (`checkresiduals`).

### Reference Workflow Diagrams
- `docs/arima_methodology_flowchart.pdf` — General end-to-end ARIMA decision flowchart
- `docs/sarima_methodology_flowchart.pdf` — General end-to-end SARIMA decision flowchart

*Note: These flowcharts serve as a general Box-Jenkins reference framework (including residual normality checks and full-sample refitting for future forecasting), whereas this specific coursework report concludes at Phase 3 (out-of-sample validation).*

## Verified Results

### Selected Models & Diagnostics
| Model | Within-Family AIC | Significant Parameters | Ljung-Box Q* (p-value) |
| :--- | :---: | :--- | :---: |
| `ARIMA(1,1,1)` | `-1585.42` | `AR(1) = 0.7474` (`p < 0.001`), `MA(1) = -0.6740` (`p < 0.001`) | `0.0035` (`p = 1.0000`) |
| `SARIMA(1,1,1)(1,1,1)₁₂` | `-1188.439` | `AR(1) = 0.6994` (`p < 0.001`), `MA(1) = -0.6962` (`p < 0.001`), `SAR(1) = 0.3795` (`p = 0.0694`), `SMA(1) = -0.3811` (`p = 0.0689`) | `2.0964` (`p = 0.9106`) |

*Note: AIC values are only used to compare candidates within the same differencing order (`d = 1` vs. `d = 1, D = 1`), not directly across ARIMA and SARIMA.*

### Out-of-Sample Forecast Accuracy (20 Months: May 2024 – Dec 2025)
| Metric | `ARIMA(1,1,1)` | `SARIMA(1,1,1)(1,1,1)₁₂` |
| :--- | :---: | :---: |
| **RMSE** | `476,948.50` | **`202,749.80`** |
| **MAE** | `347,582.41` | **`155,604`** |
| **MAPE** | `18.48%` | **`8.70%`** |

## Limitations
- Formal ADF tests after differencing remained above the 5% threshold (`ARIMA`: `ADF = -2.7925, p = 0.2558`; `SARIMA`: `ADF = -2.7526, p = 0.2786`), reflecting the steep late-period trend and moderate sample size (`n = 52` training observations).
- Seasonal coefficients `SAR(1)` (`p = 0.0694`) and `SMA(1)` (`p = 0.0689`) are significant at α = 10% rather than α = 5%, retained for joint seasonal fit and strong out-of-sample performance.

## Repository Structure
```text
indonesia-gold-price-arima-sarima/
├── docs/
│   ├── arima_methodology_flowchart.pdf
│   └── sarima_methodology_flowchart.pdf
├── report/
│   └── indonesia_gold_price_arima_sarima_report.pdf
├── scripts/
│   └── gold_price_arima_sarima.R
└── README.md
```

## Data Availability
The working spreadsheet is not committed to this repository. Monthly historical gold prices (IDR/Troy Ounce) are sourced from [exchange-rates.org](https://www.exchange-rates.org), and the 72-month vector used for reproducibility is documented inside `scripts/gold_price_arima_sarima.R`.

## Team
- **Evriza Ramadhan Maulana** — Statistics Undergraduate, Institut Teknologi Sepuluh Nopember (ITS) · [LinkedIn](https://www.linkedin.com/in/evriza-ramadhan-maulana) · [GitHub](https://github.com/Adhonevriza)
- **Fahriezal Azmi Shidqi Abdillah** — Statistics Undergraduate, Institut Teknologi Sepuluh Nopember (ITS) · [LinkedIn](https://www.linkedin.com/in/fahriezalazmi/) · [GitHub](https://github.com/azminaf)
