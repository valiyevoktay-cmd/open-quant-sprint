#### `angelo_closeloc.py`

| Check | Result | Value |
| --- | --- | --- |
| Verdict | **REJECT** | audit v1.3.3, commit 186a4af |
| Data | | panel `data/dryrun/panel/panel_1h.parquet` (`9c9f58388c203cf5`), holdout `data/dryrun/period/panel_1h.parquet` (`12ff826b85ff7fad`) |
| Causality | pass | `Causal invariance verified across 65 prefix cuts (max diff=0.00e+00, seed=2216868896)` |
| Sharpe @ 5 bps | **FAIL** | -17.81 (needs > 0), 95% CI [-19.44, -16.27] |
| Out-of-sample Sharpe | **FAIL** | -17.33 (needs > 0), 95% CI [-20.00, -14.58] |
| Lag test | **FAIL** | 2-bar lag Sharpe -19.47, 1-bar -17.81; with a 1-bar Sharpe at or below 0 the test passes if the 2-bar Sharpe is no more than 0.5 lower |
| Null check | pass | mean Sharpe +0.20, sd 0.81 |
| Wick share | pass | 2.7% of positive PnL |
| Turnover @ 5 bps | pass | 0.7231 |
| Holdout | pass | -12.93, 95% CI [-20.17, -6.07], `bar-by-bar evaluation` |
| Sharpe by fee | | 0 bps +1.59, 3 bps -10.06, 5 bps -17.81, 10 bps -36.99, tiered ~7.7 bps -28.66 |
| Break-even fee | | about 0.41 bps, interpolated between the 0 and 3 bps rows |
| PnL @ 5 bps | | gross +43.86%, fee cost +524.62%, funding drag +0.92%, net -481.67% |
| Correlation with baseline | | +0.09, hourly net returns at 5 bps |

#### `arhaan_contrarian.py`

| Check | Result | Value |
| --- | --- | --- |
| Verdict | **REJECT** | audit v1.3.3, commit 186a4af |
| Data | | panel `data/dryrun/panel/panel_1h.parquet` (`9c9f58388c203cf5`), holdout `data/dryrun/period/panel_1h.parquet` (`12ff826b85ff7fad`) |
| Causality | pass | `Causal invariance verified across 66 prefix cuts (max diff=0.00e+00, seed=759325840)` |
| Sharpe @ 5 bps | **FAIL** | -1.31 (needs > 0), 95% CI [-2.71, +0.15] includes 0 |
| Out-of-sample Sharpe | **FAIL** | -3.64 (needs > 0), 95% CI [-6.21, -1.12] |
| Lag test | pass | 2-bar lag Sharpe -1.29, 1-bar -1.32; with a 1-bar Sharpe at or below 0 the test passes if the 2-bar Sharpe is no more than 0.5 lower |
| Null check | pass | mean Sharpe -0.43, sd 0.76 |
| Wick share | pass | 2.7% of positive PnL |
| Turnover @ 5 bps | pass | 0.0830 |
| Holdout | pass | -9.13, 95% CI [-18.27, -1.55], `bar-by-bar evaluation` |
| Sharpe by fee | | 0 bps +0.22, 3 bps -0.70, 5 bps -1.31, 10 bps -2.85, tiered ~7.7 bps -2.18 |
| Break-even fee | | about 0.72 bps, interpolated between the 0 and 3 bps rows |
| PnL @ 5 bps | | gross +5.70%, fee cost +60.22%, funding drag -2.85%, net -51.66% |
| Correlation with baseline | | -0.37, hourly net returns at 5 bps |

#### `arnav_carry.py`

| Check | Result | Value |
| --- | --- | --- |
| Verdict | **REJECT** | audit v1.3.3, commit 186a4af |
| Data | | panel `data/dryrun/panel/panel_1h.parquet` (`9c9f58388c203cf5`), holdout `data/dryrun/period/panel_1h.parquet` (`12ff826b85ff7fad`) |
| Causality | pass | `Causal invariance verified across 66 prefix cuts (max diff=0.00e+00, seed=3697878207)` |
| Sharpe @ 5 bps | pass | +0.50, 95% CI [-0.97, +2.07] includes 0 |
| Out-of-sample Sharpe | **FAIL** | -0.53 (needs > 0), 95% CI [-3.13, +2.28] includes 0 |
| Lag test | pass | 2-bar lag Sharpe +0.40, 1-bar +0.50 |
| Null check | **FAIL** | mean Sharpe -0.80, sd 0.65 |
| Wick share | pass | 2.1% of positive PnL |
| Turnover @ 5 bps | pass | 0.0162 |
| Holdout | pass | -1.89, 95% CI [-12.04, +8.70] includes 0, `bar-by-bar evaluation` |
| Sharpe by fee | | 0 bps +1.04, 3 bps +0.72, 5 bps +0.50, 10 bps -0.03, tiered ~7.7 bps +0.22 |
| Break-even fee | | about 9.72 bps, interpolated between the 5 and 10 bps rows |
| PnL @ 5 bps | | gross +14.03%, fee cost +11.74%, funding drag -8.71%, net +10.99% |
| Correlation with baseline | | +0.16, hourly net returns at 5 bps |

#### `baseline_flow.py`

| Check | Result | Value |
| --- | --- | --- |
| Verdict | **REJECT** | audit v1.3.3, commit 186a4af |
| Data | | panel `data/dryrun/panel/panel_1h.parquet` (`9c9f58388c203cf5`), holdout `data/dryrun/period/panel_1h.parquet` (`12ff826b85ff7fad`) |
| Causality | pass | `Causal invariance verified across 66 prefix cuts (max diff=0.00e+00, seed=1477424244)` |
| Sharpe @ 5 bps | **FAIL** | -1.69 (needs > 0), 95% CI [-3.09, -0.17] |
| Out-of-sample Sharpe | pass | +1.51, 95% CI [-1.43, +4.09] includes 0 |
| Lag test | pass | 2-bar lag Sharpe -1.68, 1-bar -1.69; with a 1-bar Sharpe at or below 0 the test passes if the 2-bar Sharpe is no more than 0.5 lower |
| Null check | pass | mean Sharpe -0.05, sd 0.76 |
| Wick share | pass | 2.2% of positive PnL |
| Turnover @ 5 bps | pass | 0.0520 |
| Holdout | pass | +3.10, 95% CI [-6.78, +13.09] includes 0, `bar-by-bar evaluation` |
| Sharpe by fee | | 0 bps -0.27, 3 bps -1.12, 5 bps -1.69, 10 bps -3.12, tiered ~7.7 bps -2.45 |
| Break-even fee | | < 0 bps (Sharpe not above 0 at 0 bps) |
| PnL @ 5 bps | | gross -7.84%, fee cost +37.74%, funding drag -0.79%, net -44.79% |

#### `hongyu_zhu_strategy.py`

| Check | Result | Value |
| --- | --- | --- |
| Verdict | PASS | audit v1.3.3, commit 186a4af |
| Data | | panel `data/dryrun/panel/panel_1h.parquet` (`9c9f58388c203cf5`), holdout `data/dryrun/period/panel_1h.parquet` (`12ff826b85ff7fad`) |
| Causality | pass | `Causal invariance verified across 66 prefix cuts (max diff=0.00e+00, seed=2732932175)` |
| Sharpe @ 5 bps | pass | +1.28, 95% CI [-0.32, +2.81] includes 0 |
| Out-of-sample Sharpe | pass | +0.58, 95% CI [-2.42, +3.56] includes 0 |
| Lag test | pass | 2-bar lag Sharpe +1.34, 1-bar +1.28 |
| Null check | pass | mean Sharpe +0.26, sd 0.70 |
| Wick share | pass | 2.1% of positive PnL |
| Turnover @ 5 bps | pass | 0.0034 |
| Holdout | pass | -4.57, 95% CI [-13.05, +3.87] includes 0, `bar-by-bar evaluation` |
| Sharpe by fee | | 0 bps +1.49, 3 bps +1.36, 5 bps +1.28, 10 bps +1.06, tiered ~7.7 bps +1.16 |
| Break-even fee | | > 10 bps (Sharpe above 0 in every fee row) |
| PnL @ 5 bps | | gross +17.35%, fee cost +2.48%, funding drag -0.10%, net +14.97% |
| Correlation with baseline | | +0.11, hourly net returns at 5 bps |

#### `janice_gradual_catchup.py`

| Check | Result | Value |
| --- | --- | --- |
| Verdict | **REJECT** | audit v1.3.3, commit 186a4af |
| Data | | panel `data/dryrun/panel/panel_1h.parquet` (`9c9f58388c203cf5`), holdout `data/dryrun/period/panel_1h.parquet` (`12ff826b85ff7fad`) |
| Causality | pass | `Causal invariance verified across 66 prefix cuts (max diff=0.00e+00, seed=4089378623)` |
| Sharpe @ 5 bps | **FAIL** | -0.49 (needs > 0), 95% CI [-1.95, +1.00] includes 0 |
| Out-of-sample Sharpe | **FAIL** | -3.17 (needs > 0), 95% CI [-5.65, -0.70] |
| Lag test | **FAIL** | 2-bar lag Sharpe -1.28, 1-bar -0.49; with a 1-bar Sharpe at or below 0 the test passes if the 2-bar Sharpe is no more than 0.5 lower |
| Null check | pass | mean Sharpe -0.23, sd 0.84 |
| Wick share | pass | 2.7% of positive PnL |
| Turnover @ 5 bps | pass | 0.0317 |
| Holdout | pass | -5.05, 95% CI [-13.08, +2.15] includes 0, `bar-by-bar evaluation` |
| Sharpe by fee | | 0 bps +1.22, 3 bps +0.20, 5 bps -0.49, 10 bps -2.19, tiered ~7.7 bps -1.52 |
| Break-even fee | | about 3.58 bps, interpolated between the 3 and 5 bps rows |
| PnL @ 5 bps | | gross +15.38%, fee cost +23.02%, funding drag -1.07%, net -6.56% |
| Correlation with baseline | | -0.34, hourly net returns at 5 bps |

#### `janice_leadlag.py`

| Check | Result | Value |
| --- | --- | --- |
| Verdict | **REJECT** | audit v1.3.3, commit 186a4af |
| Data | | panel `data/dryrun/panel/panel_1h.parquet` (`9c9f58388c203cf5`), holdout `data/dryrun/period/panel_1h.parquet` (`12ff826b85ff7fad`) |
| Causality | pass | `Causal invariance verified across 66 prefix cuts (max diff=0.00e+00, seed=720935998)` |
| Sharpe @ 5 bps | **FAIL** | -2.09 (needs > 0), 95% CI [-3.78, -0.50] |
| Out-of-sample Sharpe | **FAIL** | -2.77 (needs > 0), 95% CI [-5.40, -0.35] |
| Lag test | pass | 2-bar lag Sharpe -2.16, 1-bar -2.09; with a 1-bar Sharpe at or below 0 the test passes if the 2-bar Sharpe is no more than 0.5 lower |
| Null check | pass | mean Sharpe +0.09, sd 0.76 |
| Wick share | pass | 2.9% of positive PnL |
| Turnover @ 5 bps | pass | 0.0220 |
| Holdout | pass | -3.72, 95% CI [-7.08, +2.52] includes 0, `bar-by-bar evaluation` |
| Sharpe by fee | | 0 bps -0.53, 3 bps -1.47, 5 bps -2.09, 10 bps -3.60, tiered ~7.7 bps -3.02 |
| Break-even fee | | < 0 bps (Sharpe not above 0 at 0 bps) |
| PnL @ 5 bps | | gross -5.68%, fee cost +16.00%, funding drag -0.24%, net -21.43% |
| Correlation with baseline | | -0.07, hourly net returns at 5 bps |
| Review flags | | `module-level mutable state (lines 121)` (manual review, not part of the verdict) |

#### `janice_slow_momentum.py`

| Check | Result | Value |
| --- | --- | --- |
| Verdict | **REJECT** | audit v1.3.3, commit 186a4af |
| Data | | panel `data/dryrun/panel/panel_1h.parquet` (`9c9f58388c203cf5`), holdout `data/dryrun/period/panel_1h.parquet` (`12ff826b85ff7fad`) |
| Causality | pass | `Causal invariance verified across 66 prefix cuts (max diff=0.00e+00, seed=2064778968)` |
| Sharpe @ 5 bps | **FAIL** | -0.16 (needs > 0), 95% CI [-1.58, +1.42] includes 0 |
| Out-of-sample Sharpe | pass | +1.12, 95% CI [-1.79, +3.86] includes 0 |
| Lag test | pass | 2-bar lag Sharpe -0.08, 1-bar -0.16; with a 1-bar Sharpe at or below 0 the test passes if the 2-bar Sharpe is no more than 0.5 lower |
| Null check | pass | mean Sharpe +0.49, sd 0.78 |
| Wick share | pass | 2.2% of positive PnL |
| Turnover @ 5 bps | pass | 0.0209 |
| Holdout | pass | +0.42, 95% CI [-8.92, +11.08] includes 0, `bar-by-bar evaluation` |
| Sharpe by fee | | 0 bps +0.32, 3 bps +0.03, 5 bps -0.16, 10 bps -0.64, tiered ~7.7 bps -0.45 |
| Break-even fee | | about 3.32 bps, interpolated between the 3 and 5 bps rows |
| PnL @ 5 bps | | gross +12.75%, fee cost +15.18%, funding drag +2.72%, net -5.14% |
| Correlation with baseline | | +0.35, hourly net returns at 5 bps |

#### `leaky_example.py`

| Check | Result | Value |
| --- | --- | --- |
| Verdict | **REJECT** | audit v1.3.3, commit 186a4af |
| Data | | panel `data/dryrun/panel/panel_1h.parquet` (`9c9f58388c203cf5`), holdout `data/dryrun/period/panel_1h.parquet` (`12ff826b85ff7fad`) |
| Causality | **FAIL** | `Look-ahead leak detected at 2025-07-16 14:00:00+00:00: max\|w_trunc - w_full\| = 3.537e+00 > 1.0e-09 (seed=3345639208)` |
| Sharpe @ 5 bps | **FAIL** | -9.03 (needs > 0), 95% CI [-10.77, -7.23] |
| Out-of-sample Sharpe | **FAIL** | -13.74 (needs > 0), 95% CI [-16.67, -10.89] |
| Lag test | **FAIL** | 2-bar lag Sharpe -10.39, 1-bar -9.03; with a 1-bar Sharpe at or below 0 the test passes if the 2-bar Sharpe is no more than 0.5 lower |
| Null check | pass | mean Sharpe +0.03, sd 0.78 |
| Wick share | pass | 0.9% of positive PnL |
| Turnover @ 5 bps | pass | 1.3630 |
| Holdout | **FAIL** | `Holdout look-ahead: one-shot weights differ from bar-by-bar weights (max diff=1.125e-01)` |
| Sharpe by fee | | 0 bps -0.03, 3 bps -5.43, 5 bps -9.03, 10 bps -18.02, tiered ~7.7 bps -13.95 |
| Break-even fee | | < 0 bps (Sharpe not above 0 at 0 bps) |
| PnL @ 5 bps | | gross -2.97%, fee cost +988.96%, funding drag -0.21%, net -991.72% |
| Correlation with baseline | | -0.06, hourly net returns at 5 bps |
| Review flags | | `negative shift or centered window (lines 20)` (manual review, not part of the verdict) |

#### `tanmay_flow.py`

| Check | Result | Value |
| --- | --- | --- |
| Verdict | **REJECT** | audit v1.3.3, commit 186a4af |
| Data | | panel `data/dryrun/panel/panel_1h.parquet` (`9c9f58388c203cf5`), holdout `data/dryrun/period/panel_1h.parquet` (`12ff826b85ff7fad`) |
| Causality | pass | `Causal invariance verified across 66 prefix cuts (max diff=0.00e+00, seed=3575367493)` |
| Sharpe @ 5 bps | **FAIL** | -8.65 (needs > 0), 95% CI [-10.37, -7.02] |
| Out-of-sample Sharpe | **FAIL** | -9.09 (needs > 0), 95% CI [-12.22, -6.39] |
| Lag test | pass | 2-bar lag Sharpe -9.02, 1-bar -8.65; with a 1-bar Sharpe at or below 0 the test passes if the 2-bar Sharpe is no more than 0.5 lower |
| Null check | pass | mean Sharpe +0.45, sd 0.73 |
| Wick share | pass | 2.1% of positive PnL |
| Turnover @ 5 bps | pass | 0.2731 |
| Holdout | pass | -3.19, 95% CI [-12.03, +6.78] includes 0, `bar-by-bar evaluation` |
| Sharpe by fee | | 0 bps -0.13, 3 bps -5.24, 5 bps -8.65, 10 bps -17.13, tiered ~7.7 bps -13.51 |
| Break-even fee | | < 0 bps (Sharpe not above 0 at 0 bps) |
| PnL @ 5 bps | | gross +0.67%, fee cost +198.13%, funding drag +3.66%, net -201.11% |
| Correlation with baseline | | +0.55, hourly net returns at 5 bps |

#### `template.py`

| Check | Result | Value |
| --- | --- | --- |
| Verdict | **REJECT** | audit v1.3.3, commit 186a4af |
| Data | | panel `data/dryrun/panel/panel_1h.parquet` (`9c9f58388c203cf5`), holdout `data/dryrun/period/panel_1h.parquet` (`12ff826b85ff7fad`) |
| Causality | pass | `Causal invariance verified across 65 prefix cuts (max diff=0.00e+00, seed=744663912)` |
| Sharpe @ 5 bps | **FAIL** | -0.67 (needs > 0), 95% CI [-2.16, +0.76] includes 0 |
| Out-of-sample Sharpe | pass | +2.95, 95% CI [+0.24, +5.29] |
| Lag test | pass | 2-bar lag Sharpe -0.56, 1-bar -0.67; with a 1-bar Sharpe at or below 0 the test passes if the 2-bar Sharpe is no more than 0.5 lower |
| Null check | pass | mean Sharpe +0.23, sd 0.75 |
| Wick share | pass | 2.4% of positive PnL |
| Turnover @ 5 bps | pass | 0.0742 |
| Holdout | pass | +2.71, 95% CI [-7.79, +12.52] includes 0, `bar-by-bar evaluation` |
| Sharpe by fee | | 0 bps +1.02, 3 bps +0.01, 5 bps -0.67, 10 bps -2.36, tiered ~7.7 bps -1.58 |
| Break-even fee | | about 3.03 bps, interpolated between the 3 and 5 bps rows |
| PnL @ 5 bps | | gross +35.28%, fee cost +53.81%, funding drag +2.76%, net -21.30% |
| Correlation with baseline | | +0.57, hourly net returns at 5 bps |
