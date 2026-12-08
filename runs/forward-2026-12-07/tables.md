#### `angelo_closeloc.py`

| Check | Result | Value |
| --- | --- | --- |
| Verdict | **REJECT** | audit v1.3.3, commit 186a4af |
| Data | | panel `data/forward/panel/panel_1h.parquet` (`5b27fa1a4863056d`), holdout `data/forward/period/panel_1h.parquet` (`4bc97ab62da6cda3`) |
| Causality | pass | `Causal invariance verified across 66 prefix cuts (max diff=0.00e+00, seed=3778281588)` |
| Sharpe @ 5 bps | **FAIL** | -17.22 (needs > 0), 95% CI [-18.64, -15.86] |
| Out-of-sample Sharpe | **FAIL** | -14.84 (needs > 0), 95% CI [-17.15, -12.71] |
| Lag test | **FAIL** | 2-bar lag Sharpe -18.31, 1-bar -17.22; with a 1-bar Sharpe at or below 0 the test passes if the 2-bar Sharpe is no more than 0.5 lower |
| Null check | pass | mean Sharpe +0.09, sd 0.76 |
| Wick share | pass | 2.9% of positive PnL |
| Turnover @ 5 bps | pass | 0.7255 |
| Holdout | pass | -30.60, 95% CI [-45.88, -20.32], `bar-by-bar evaluation` |
| Sharpe by fee | | 0 bps +1.28, 3 bps -9.83, 5 bps -17.22, 10 bps -35.53, tiered ~7.7 bps -27.64 |
| Break-even fee | | about 0.35 bps, interpolated between the 0 and 3 bps rows |
| PnL @ 5 bps | | gross +42.42%, fee cost +600.74%, funding drag +1.02%, net -559.35% |
| Correlation with baseline | | +0.09, hourly net returns at 5 bps |

#### `arhaan_contrarian.py`

| Check | Result | Value |
| --- | --- | --- |
| Verdict | **REJECT** | audit v1.3.3, commit 186a4af |
| Data | | panel `data/forward/panel/panel_1h.parquet` (`5b27fa1a4863056d`), holdout `data/forward/period/panel_1h.parquet` (`4bc97ab62da6cda3`) |
| Causality | pass | `Causal invariance verified across 66 prefix cuts (max diff=0.00e+00, seed=813207143)` |
| Sharpe @ 5 bps | **FAIL** | -1.41 (needs > 0), 95% CI [-2.72, -0.07] |
| Out-of-sample Sharpe | **FAIL** | -3.57 (needs > 0), 95% CI [-5.89, -0.97] |
| Lag test | pass | 2-bar lag Sharpe -1.37, 1-bar -1.41; with a 1-bar Sharpe at or below 0 the test passes if the 2-bar Sharpe is no more than 0.5 lower |
| Null check | pass | mean Sharpe -0.28, sd 0.72 |
| Wick share | pass | 2.8% of positive PnL |
| Turnover @ 5 bps | pass | 0.0833 |
| Holdout | pass | +5.97, 95% CI [-4.54, +16.42] includes 0, `bar-by-bar evaluation` |
| Sharpe by fee | | 0 bps +0.07, 3 bps -0.81, 5 bps -1.41, 10 bps -2.89, tiered ~7.7 bps -2.25 |
| Break-even fee | | about 0.24 bps, interpolated between the 0 and 3 bps rows |
| PnL @ 5 bps | | gross +0.18%, fee cost +68.93%, funding drag -3.29%, net -65.46% |
| Correlation with baseline | | -0.39, hourly net returns at 5 bps |

#### `arnav_carry.py`

| Check | Result | Value |
| --- | --- | --- |
| Verdict | **REJECT** | audit v1.3.3, commit 186a4af |
| Data | | panel `data/forward/panel/panel_1h.parquet` (`5b27fa1a4863056d`), holdout `data/forward/period/panel_1h.parquet` (`4bc97ab62da6cda3`) |
| Causality | pass | `Causal invariance verified across 66 prefix cuts (max diff=0.00e+00, seed=937440040)` |
| Sharpe @ 5 bps | pass | +0.24, 95% CI [-1.12, +1.64] includes 0 |
| Out-of-sample Sharpe | **FAIL** | -1.09 (needs > 0), 95% CI [-3.42, +1.44] includes 0 |
| Lag test | pass | 2-bar lag Sharpe +0.16, 1-bar +0.24 |
| Null check | pass | mean Sharpe -0.63, sd 0.59 |
| Wick share | pass | 2.1% of positive PnL |
| Turnover @ 5 bps | pass | 0.0166 |
| Holdout | pass | +5.48, 95% CI [-0.92, +11.96] includes 0, `bar-by-bar evaluation` |
| Sharpe by fee | | 0 bps +0.77, 3 bps +0.45, 5 bps +0.24, 10 bps -0.29, tiered ~7.7 bps -0.04 |
| Break-even fee | | about 7.26 bps, interpolated between the 5 and 10 bps rows |
| PnL @ 5 bps | | gross +10.65%, fee cost +13.73%, funding drag -9.33%, net +6.24% |
| Correlation with baseline | | +0.14, hourly net returns at 5 bps |

#### `baseline_flow.py`

| Check | Result | Value |
| --- | --- | --- |
| Verdict | **REJECT** | audit v1.3.3, commit 186a4af |
| Data | | panel `data/forward/panel/panel_1h.parquet` (`5b27fa1a4863056d`), holdout `data/forward/period/panel_1h.parquet` (`4bc97ab62da6cda3`) |
| Causality | pass | `Causal invariance verified across 65 prefix cuts (max diff=0.00e+00, seed=82671961)` |
| Sharpe @ 5 bps | **FAIL** | -1.30 (needs > 0), 95% CI [-2.72, +0.10] includes 0 |
| Out-of-sample Sharpe | pass | +2.21, 95% CI [-0.27, +5.13] includes 0 |
| Lag test | pass | 2-bar lag Sharpe -1.35, 1-bar -1.30; with a 1-bar Sharpe at or below 0 the test passes if the 2-bar Sharpe is no more than 0.5 lower |
| Null check | pass | mean Sharpe +0.03, sd 0.67 |
| Wick share | pass | 2.2% of positive PnL |
| Turnover @ 5 bps | pass | 0.0526 |
| Holdout | pass | -5.18, 95% CI [-17.15, +5.38] includes 0, `bar-by-bar evaluation` |
| Sharpe by fee | | 0 bps +0.10, 3 bps -0.74, 5 bps -1.30, 10 bps -2.71, tiered ~7.7 bps -2.05 |
| Break-even fee | | about 0.36 bps, interpolated between the 0 and 3 bps rows |
| PnL @ 5 bps | | gross +2.48%, fee cost +43.56%, funding drag -0.78%, net -40.30% |

#### `hongyu_zhu_strategy.py`

| Check | Result | Value |
| --- | --- | --- |
| Verdict | **REJECT** | audit v1.3.3, commit 186a4af |
| Data | | panel `data/forward/panel/panel_1h.parquet` (`5b27fa1a4863056d`), holdout `data/forward/period/panel_1h.parquet` (`4bc97ab62da6cda3`) |
| Causality | pass | `Causal invariance verified across 66 prefix cuts (max diff=0.00e+00, seed=3368583211)` |
| Sharpe @ 5 bps | pass | +0.80, 95% CI [-0.67, +2.26] includes 0 |
| Out-of-sample Sharpe | **FAIL** | -1.44 (needs > 0), 95% CI [-4.08, +1.46] includes 0 |
| Lag test | pass | 2-bar lag Sharpe +0.89, 1-bar +0.80 |
| Null check | pass | mean Sharpe +0.04, sd 0.68 |
| Wick share | pass | 2.1% of positive PnL |
| Turnover @ 5 bps | pass | 0.0033 |
| Holdout | pass | -4.93, 95% CI [-14.38, +0.54] includes 0, `bar-by-bar evaluation` |
| Sharpe by fee | | 0 bps +1.01, 3 bps +0.88, 5 bps +0.80, 10 bps +0.59, tiered ~7.7 bps +0.68 |
| Break-even fee | | > 10 bps (Sharpe above 0 in every fee row) |
| PnL @ 5 bps | | gross +13.16%, fee cost +2.77%, funding drag -0.13%, net +10.51% |
| Correlation with baseline | | +0.11, hourly net returns at 5 bps |

#### `janice_gradual_catchup.py`

| Check | Result | Value |
| --- | --- | --- |
| Verdict | **REJECT** | audit v1.3.3, commit 186a4af |
| Data | | panel `data/forward/panel/panel_1h.parquet` (`5b27fa1a4863056d`), holdout `data/forward/period/panel_1h.parquet` (`4bc97ab62da6cda3`) |
| Causality | pass | `Causal invariance verified across 66 prefix cuts (max diff=0.00e+00, seed=3908079380)` |
| Sharpe @ 5 bps | **FAIL** | -0.91 (needs > 0), 95% CI [-2.23, +0.49] includes 0 |
| Out-of-sample Sharpe | **FAIL** | -3.54 (needs > 0), 95% CI [-5.72, -1.20] |
| Lag test | **FAIL** | 2-bar lag Sharpe -1.67, 1-bar -0.91; with a 1-bar Sharpe at or below 0 the test passes if the 2-bar Sharpe is no more than 0.5 lower |
| Null check | pass | mean Sharpe -0.18, sd 0.69 |
| Wick share | pass | 2.9% of positive PnL |
| Turnover @ 5 bps | pass | 0.0319 |
| Holdout | pass | +4.67, 95% CI [-4.85, +12.66] includes 0, `bar-by-bar evaluation` |
| Sharpe by fee | | 0 bps +0.69, 3 bps -0.27, 5 bps -0.91, 10 bps -2.50, tiered ~7.7 bps -1.88 |
| Break-even fee | | about 2.16 bps, interpolated between the 0 and 3 bps rows |
| PnL @ 5 bps | | gross +10.11%, fee cost +26.45%, funding drag -1.23%, net -15.10% |
| Correlation with baseline | | -0.36, hourly net returns at 5 bps |

#### `janice_leadlag.py`

| Check | Result | Value |
| --- | --- | --- |
| Verdict | **REJECT** | audit v1.3.3, commit 186a4af |
| Data | | panel `data/forward/panel/panel_1h.parquet` (`5b27fa1a4863056d`), holdout `data/forward/period/panel_1h.parquet` (`4bc97ab62da6cda3`) |
| Causality | pass | `Causal invariance verified across 66 prefix cuts (max diff=0.00e+00, seed=3710430875)` |
| Sharpe @ 5 bps | **FAIL** | -1.85 (needs > 0), 95% CI [-3.24, -0.55] |
| Out-of-sample Sharpe | **FAIL** | -2.08 (needs > 0), 95% CI [-4.11, -0.01] |
| Lag test | pass | 2-bar lag Sharpe -2.22, 1-bar -1.85; with a 1-bar Sharpe at or below 0 the test passes if the 2-bar Sharpe is no more than 0.5 lower |
| Null check | pass | mean Sharpe -0.04, sd 0.71 |
| Wick share | pass | 3.2% of positive PnL |
| Turnover @ 5 bps | pass | 0.0218 |
| Holdout | pass | -4.45, 95% CI [-9.10, +2.40] includes 0, `bar-by-bar evaluation` |
| Sharpe by fee | | 0 bps -0.43, 3 bps -1.28, 5 bps -1.85, 10 bps -3.23, tiered ~7.7 bps -2.71 |
| Break-even fee | | < 0 bps (Sharpe not above 0 at 0 bps) |
| PnL @ 5 bps | | gross -5.68%, fee cost +18.05%, funding drag -0.25%, net -23.48% |
| Correlation with baseline | | -0.07, hourly net returns at 5 bps |
| Review flags | | `module-level mutable state (lines 121)` (manual review, not part of the verdict) |

#### `janice_slow_momentum.py`

| Check | Result | Value |
| --- | --- | --- |
| Verdict | **REJECT** | audit v1.3.3, commit 186a4af |
| Data | | panel `data/forward/panel/panel_1h.parquet` (`5b27fa1a4863056d`), holdout `data/forward/period/panel_1h.parquet` (`4bc97ab62da6cda3`) |
| Causality | pass | `Causal invariance verified across 66 prefix cuts (max diff=0.00e+00, seed=3919184619)` |
| Sharpe @ 5 bps | **FAIL** | -0.14 (needs > 0), 95% CI [-1.59, +1.30] includes 0 |
| Out-of-sample Sharpe | pass | +1.09, 95% CI [-1.88, +3.92] includes 0 |
| Lag test | pass | 2-bar lag Sharpe -0.03, 1-bar -0.14; with a 1-bar Sharpe at or below 0 the test passes if the 2-bar Sharpe is no more than 0.5 lower |
| Null check | pass | mean Sharpe +0.37, sd 0.72 |
| Wick share | pass | 2.4% of positive PnL |
| Turnover @ 5 bps | pass | 0.0211 |
| Holdout | pass | -2.94, 95% CI [-10.80, +6.66] includes 0, `bar-by-bar evaluation` |
| Sharpe by fee | | 0 bps +0.32, 3 bps +0.04, 5 bps -0.14, 10 bps -0.60, tiered ~7.7 bps -0.42 |
| Break-even fee | | about 3.44 bps, interpolated between the 3 and 5 bps rows |
| PnL @ 5 bps | | gross +15.07%, fee cost +17.43%, funding drag +2.97%, net -5.33% |
| Correlation with baseline | | +0.35, hourly net returns at 5 bps |

#### `leaky_example.py`

| Check | Result | Value |
| --- | --- | --- |
| Verdict | **REJECT** | audit v1.3.3, commit 186a4af |
| Data | | panel `data/forward/panel/panel_1h.parquet` (`5b27fa1a4863056d`), holdout `data/forward/period/panel_1h.parquet` (`4bc97ab62da6cda3`) |
| Causality | **FAIL** | `Look-ahead leak detected at 2025-08-01 07:00:00+00:00: max\|w_trunc - w_full\| = 3.638e+00 > 1.0e-09 (seed=955287664)` |
| Sharpe @ 5 bps | **FAIL** | -9.16 (needs > 0), 95% CI [-10.72, -7.59] |
| Out-of-sample Sharpe | **FAIL** | -11.74 (needs > 0), 95% CI [-14.37, -8.96] |
| Lag test | **FAIL** | 2-bar lag Sharpe -10.42, 1-bar -9.16; with a 1-bar Sharpe at or below 0 the test passes if the 2-bar Sharpe is no more than 0.5 lower |
| Null check | pass | mean Sharpe -0.02, sd 0.75 |
| Wick share | pass | 0.9% of positive PnL |
| Turnover @ 5 bps | pass | 1.3659 |
| Holdout | **FAIL** | `Holdout look-ahead: one-shot weights differ from bar-by-bar weights (max diff=1.309e-01)` |
| Sharpe by fee | | 0 bps -0.02, 3 bps -5.51, 5 bps -9.16, 10 bps -18.28, tiered ~7.7 bps -14.16 |
| Break-even fee | | < 0 bps (Sharpe not above 0 at 0 bps) |
| PnL @ 5 bps | | gross -2.79%, fee cost +1130.96%, funding drag -0.06%, net -1133.69% |
| Correlation with baseline | | -0.04, hourly net returns at 5 bps |
| Review flags | | `negative shift or centered window (lines 20)` (manual review, not part of the verdict) |

#### `tanmay_flow.py`

| Check | Result | Value |
| --- | --- | --- |
| Verdict | **REJECT** | audit v1.3.3, commit 186a4af |
| Data | | panel `data/forward/panel/panel_1h.parquet` (`5b27fa1a4863056d`), holdout `data/forward/period/panel_1h.parquet` (`4bc97ab62da6cda3`) |
| Causality | pass | `Causal invariance verified across 66 prefix cuts (max diff=0.00e+00, seed=3971616254)` |
| Sharpe @ 5 bps | **FAIL** | -8.22 (needs > 0), 95% CI [-9.66, -6.70] |
| Out-of-sample Sharpe | **FAIL** | -6.07 (needs > 0), 95% CI [-8.61, -3.40] |
| Lag test | pass | 2-bar lag Sharpe -8.42, 1-bar -8.22; with a 1-bar Sharpe at or below 0 the test passes if the 2-bar Sharpe is no more than 0.5 lower |
| Null check | pass | mean Sharpe +0.35, sd 0.71 |
| Wick share | pass | 2.1% of positive PnL |
| Turnover @ 5 bps | pass | 0.2752 |
| Holdout | pass | -11.62, 95% CI [-24.24, -0.93], `bar-by-bar evaluation` |
| Sharpe by fee | | 0 bps +0.13, 3 bps -4.88, 5 bps -8.22, 10 bps -16.54, tiered ~7.7 bps -12.99 |
| Break-even fee | | about 0.08 bps, interpolated between the 0 and 3 bps rows |
| PnL @ 5 bps | | gross +7.35%, fee cost +227.83%, funding drag +3.84%, net -224.32% |
| Correlation with baseline | | +0.53, hourly net returns at 5 bps |

#### `template.py`

| Check | Result | Value |
| --- | --- | --- |
| Verdict | **REJECT** | audit v1.3.3, commit 186a4af |
| Data | | panel `data/forward/panel/panel_1h.parquet` (`5b27fa1a4863056d`), holdout `data/forward/period/panel_1h.parquet` (`4bc97ab62da6cda3`) |
| Causality | pass | `Causal invariance verified across 66 prefix cuts (max diff=0.00e+00, seed=4162534619)` |
| Sharpe @ 5 bps | **FAIL** | -0.80 (needs > 0), 95% CI [-2.20, +0.57] includes 0 |
| Out-of-sample Sharpe | pass | +2.18, 95% CI [-0.61, +4.81] includes 0 |
| Lag test | pass | 2-bar lag Sharpe -0.69, 1-bar -0.80; with a 1-bar Sharpe at or below 0 the test passes if the 2-bar Sharpe is no more than 0.5 lower |
| Null check | pass | mean Sharpe +0.22, sd 0.76 |
| Wick share | pass | 2.4% of positive PnL |
| Turnover @ 5 bps | pass | 0.0745 |
| Holdout | pass | -4.67, 95% CI [-13.35, +5.92] includes 0, `bar-by-bar evaluation` |
| Sharpe by fee | | 0 bps +0.84, 3 bps -0.14, 5 bps -0.80, 10 bps -2.44, tiered ~7.7 bps -1.69 |
| Break-even fee | | about 2.57 bps, interpolated between the 0 and 3 bps rows |
| PnL @ 5 bps | | gross +34.81%, fee cost +61.66%, funding drag +3.17%, net -30.03% |
| Correlation with baseline | | +0.59, hourly net returns at 5 bps |
