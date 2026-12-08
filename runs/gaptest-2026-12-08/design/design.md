# Gap test. Design written before the forward data exist

Written on December 7, 2026, from about 00:15 UTC, before the forward files of the official run are built (the run starts at about 02:00 UTC). The final version is the one whose SHA-256 is in `design_sha256.txt`, taken before any forward file existed. Nothing in it may change after that. Anything added later goes into a dated addendum at the end, marked as written after the forward data existed.

## 1. Why

Section 8.6 of the paper says that no test runs the backtest or the full audit on a panel with a gap. The training and holdout panels have none, while the forward period may have some. This test runs the frozen audit on the dry-run split with gaps cut into it, the way the data builder would leave them, and records what each strategy does.

It is outside the sprint's protocol, like the studies of Section 3. It cannot change any official result. In particular, if a strategy fails on a gap in the forward run, this test does not excuse or undo that failure. Under RULES the strategy stays failed, and the test only describes how the code behaves.

## 2. What the code does with a gap (read at the tag, 186a4af)

- **Builder.** `autoclean_market_data` in `src/quality.py` puts every symbol on one hourly grid from the first to the last timestamp of the file and carries the close forward with `ffill(limit=3)`. A filled bar has open, high and low equal to the close and zero volume, quote volume, taker volume, trades and funding. A gap of up to three hours is filled. **A longer gap has its first three hours filled and the rest dropped.** RULES step 2 describes it as "fills a gap of up to 3 hours … and drops the hours of a longer gap", and the docstring of `src/contrib/janice_gaps.py` the same way, which is not exact. Section 8.6 of the paper says only that the builder fills a gap of up to three hours. Hours missing for every symbol at the end of a file are not added, since the grid ends at the last timestamp. Hours missing for one symbol at the start of a file are not filled, since the symbol has no earlier bar in the file.
- **Backtest.** `run_backtest` in `src/backtest.py` shifts weights and computes returns per symbol by row, not by clock. After a dropped gap, the return across the whole gap is booked in the first hour after it, with the weight computed on the last bar before it (a filled bar, for a gap longer than three hours). A filled hour has zero funding and a dropped hour has no row, so a settlement in such an hour is lost.
- **Backtest of the period.** `evaluate_holdout` runs the backtest on the period rows alone, so the first period bar of each symbol has no return, and the move from a symbol's last panel bar to its first period bar is not counted. The interval of the holdout Sharpe ratio is a block bootstrap with a fixed seed (`src/stats.py`, `seed=0`). Its blocks depend on the number of returns, so with fewer rows part of a change in the interval comes from resampling, while the point estimate has no random part.
- **Audit.** `main` in `src/audit.py` stops with exit code 2 and no log record, before any strategy runs, if the first timestamp of the period file is not one hour after the last one of the panel. It compares the files as a whole, so one symbol starting late passes it. `evaluate_holdout` feeds the period one timestamp at a time and compares the bar-by-bar weights with a one-shot run. The data quality gate (DQS ≥ 80) is computed on the training panel only. A PASS needs every check on the training panel and a holdout status of "ok" (`src/audit.py`, lines 440–450), so a crash on the period would turn a PASS into a REJECT. A crash on the training panel gives a REJECT with "Strategy execution crashed", no holdout evaluation and exit code 1 (`src/audit.py`, lines 392–410).
- **Strategies.**
  - The three Track 03 strategies stop on a panel that is not complete on the hourly grid ("Expected complete BTC/ETH plus 18-alt cross-sections", `strategies/janice_leadlag.py`, lines 41–42). They are wrapped by `src/contrib/janice_gaps.on_full_grid`, which puts the panel on the full grid, carries each symbol's close forward with no limit, and leaves out cells before a symbol's first bar. A symbol that starts late in the panel therefore still stops all three.
  - `janice_leadlag` and `janice_gradual_catchup` build a lead signal from BTCUSDT and ETHUSDT weighted by quote volume (`strategies/janice_leadlag.py`, lines 59–60, and `src/contrib/janice_alternatives.py`, lines 63–64). In an hour where both have zero quote volume the signal is NaN, and the 168-hour rolling beta after it (shifted by one hour) is NaN as well, so for about a week after any hour filled for both leaders neither strategy can open a new position. Both decide at 00:00, 08:00 and 16:00 only. At the next decision `janice_leadlag` closes its book and stays flat (`strategies/janice_leadlag.py`, lines 103–105), while `janice_gradual_catchup` keeps three quarters of its book at each decision, so its book decays (`src/contrib/janice_alternatives.py`, lines 161 and 178). Nothing stops and no weight is NaN.
  - `src/contrib/angelo.py`, `src/contrib/tanmay.py` and `features.taker_flow_imbalance` guard their divisions by volume and trades. NaN or infinite weights are set to 0 by the harness (`src/backtest.py`, line 51).
  - No strategy file or imported module reads files or the network (scan of December 7).
- **Official run.** `run_forward.ps1` records, for both files, whether every symbol has the expected first bar, last bar and number of bars (`bars_expected.txt`). A symbol that starts late in the panel, or a dropped hour anywhere, shows there as DIFFERS. Filled bars keep the count and do not.

## 3. Data and code

- Code. The clone `D:\oqs-dryrun` at the tag `sprint-01-freeze` (186a4af), unchanged. The official clone `D:\oqs-forward` is not used.
- Data. The dry-run split of December 5, cut from `data/train_1h.parquet` of the tag. Panel `data/dryrun/panel/panel_1h.parquet` from 2025-01-01 00:00 to 2026-08-28 14:00 (14,511 hours), period `data/dryrun/period/panel_1h.parquet` from 2026-08-28 15:00 to 2026-09-12 14:00 (360 hours, the length of the forward period). Nothing is downloaded, and no forward data are read.
- How a gap is made. `make_gaps.py` (next to this file) deletes rows from the clean file and passes it through the builder's own cleaner, `src.quality.autoclean_market_data`, then `src.schema.enforce_schema`, as `data/build_dataset.py` does. It first checks that the cleaner leaves the unmodified files unchanged, and it stops if it does not, or if a size differs from section 4.
- Each scenario has its files in `data/gaptest/<scenario>/panel/` and `data/gaptest/<scenario>/period/` of the dry clone, with their SHA-256 in `data/gaptest/<scenario>/sha256.txt`. A file that is not changed is copied as it is, so its SHA-256 equals the one in the baseline's records.

## 4. Scenarios

The 20 symbols of the panel. Funding settles at 00:00, 08:00 and 16:00. Times are UTC.

| Run | Where | Rows deleted | What the builder's cleaner leaves |
|---|---|---|---|
| S0 | period | the first hour, 2026-08-28 15:00, for all 20 symbols | the period starts at 16:00, and the audit must stop on the start check |
| R1 | period, each gap in one symbol | (a) DOGEUSDT 2026-09-01 10:00–12:00, 3 hours | 3 filled bars |
| | | (b) SOLUSDT 2026-09-03 05:00–10:00, 6 hours, with the 08:00 settlement | 05:00–07:00 filled, 08:00–10:00 missing |
| | | (c) BTCUSDT 2026-09-09 15:00–16:00, 2 hours, with the 16:00 settlement | 2 filled bars, the settlement lost |
| | | (i) ETHUSDT 2026-08-28 15:00–16:00, the first 2 hours | not filled, ETHUSDT starts at 17:00, and the file-level start check still passes |
| | | (j) BNBUSDT 2026-09-12 13:00–14:00, the last 2 hours | 2 filled bars, since the grid runs to the last hour of the other symbols |
| R2 | period, all symbols | (d) 2026-08-31 12:00, 1 hour | 1 filled hour for all |
| | | (e) 2026-09-06 22:00 to 2026-09-07 03:00, 6 hours, over Monday 00:00 | 22:00, 23:00 and 00:00 filled, 01:00–03:00 missing for all |
| | | (f) 2026-09-12 13:00–14:00, the last 2 hours | the period ends at 12:00 |
| R3 | panel, period clean | (g) XRPUSDT 2026-08-20 03:00–08:00, 6 hours, with the 08:00 settlement | 03:00–05:00 filled, 06:00–08:00 missing |
| | | (h) 2026-08-25 09:00–10:00, 2 hours, all symbols | 2 filled hours for all |
| R4 | panel, period clean | (k) SUIUSDT 2025-01-01 00:00–01:00, the first 2 hours | not filled, SUIUSDT starts at 02:00 |

Sizes after the cleaner. S0 period 359 timestamps and 7,180 rows. R1 period 360 timestamps and 7,195 rows (10 filled). R2 period 355 timestamps and 7,100 rows (80 filled). R3 panel 14,511 timestamps and 290,217 rows (43 filled). R4 panel 14,511 timestamps and 290,218 rows (none filled). The clean files have no bar with zero volume, so a filled bar is one with zero volume.

R4 was added at about 00:32 UTC, after the audit of this design (section 5) found that a symbol starting late in the panel stops the Track 03 strategies.

## 5. What was known before this design was final

The test is not blind in every part, and this section says where. All of it comes from the dry-run data, none from forward data.

- At about 00:20 UTC `make_gaps.py` built S0 to R3. At about 00:32 UTC it was run again and added R4, after checking that the files already built still had their recorded hashes. Every size in section 4 matched, and spot checks of single hours (SOLUSDT on September 3 filled at 07:00 and missing at 08:00, ETHUSDT on August 28 missing at 16:00 and present at 17:00, BNBUSDT on September 12 filled at 14:00, BTCUSDT on September 7 filled at 00:00 and missing at 01:00 (a later check found the same for all 20 symbols), XRPUSDT on August 20 filled at 05:00 and missing at 06:00, SUIUSDT first at 02:00 on January 1, 2025) gave the table's result.
- Between about 00:23 and 00:31 UTC a read-only audit of this design, done by a separate agent, ran these probes. It did not run `src.audit`.
  - The continuation check on S0 to R3, with the command of section 6. S0 gave one error, that all 20 symbols start at 16:00 instead of 15:00. R1 gave three warnings and no error. They named ETHUSDT missing from 15:00 to 16:00 on August 28, SOLUSDT missing from 08:00 to 10:00 on September 3, and all 10 bars with zero volume by symbol and hour. R2 gave two warnings and no error. They named all 20 symbols missing from 01:00 to 03:00 on September 7 and from 13:00 to 14:00 on September 12, and 80 bars with zero volume, with the hours of the first 5 symbols and "+15 more symbols", because the check shows at most five. R3 gave "no problems". At about 00:40 UTC the check was run on S0 to R4 and its full output saved next to this file as `continuation_before_runs.txt`, with the same result and "no problems" for R4.
  - `audit_dataset` on the R3 panel, with a DQS of 99.93, the same as on the clean panel.
  - One-shot weights of the 10 strategies other than `leaky_example` on the last 1,300 to 2,500 hours of the panel followed by the R1 or R2 period, and the holdout Sharpe ratio computed from them. On the clean period this reproduced the baseline's holdout Sharpe ratio of each of the 10. In R1 the largest change was `arnav_carry` at +0.423 (from −1.889 to −1.466), and every other change was smaller than 0.42. In R2 `janice_leadlag` went from −3.72 to −6.35 and `janice_gradual_catchup` from −5.05 to +2.83, because from the filled hour of August 31 neither can open a new position (section 2). Every other change in R2 was smaller than 1 (the largest being `angelo_closeloc` at −0.91 and `arnav_carry` at +0.79). Only these figures were kept. `leaky_example` cannot be computed this way, since its holdout figure comes from the bar-by-bar weights, which differ from its one-shot weights by construction.
  - For the 10 strategies other than `leaky_example`, weights from panels cut at six hours around the gaps (August 28 15:00 and 17:00, September 3 08:00 and 11:00, September 7 00:00 and 04:00) equalled the one-shot weights.
  - On a short panel with the first two hours of SOLUSDT removed, the three Track 03 strategies stopped with "Expected complete BTC/ETH plus 18-alt cross-sections".
- Not known before the runs. Whether the full audit runs to a report for every strategy in R1, R2 and R4, including the bar-by-bar stream over the whole period in a sandbox; the holdout statuses and verdicts the audit gives; every training-panel figure of R3 and R4; how the R3 gaps move the Track 03 books and hongyu's PASS.

## 6. What is run

For each scenario the continuation check of RULES step 2 runs first, with the dry period's end.

```
python -m src.contrib.yousof --continuation data/gaptest/<scenario>/panel/panel_1h.parquet data/gaptest/<scenario>/period/panel_1h.parquet --as-of 2026-09-12T15:30 --end 2026-09-12T14:00
```

Then each strategy runs with the command of RULES step 4 on the scenario's files, with a log of its own, and with the causality seed of its baseline record (the `causality_seed` of `runs/dryrun-train/log.jsonl`). With the same seed the random cuts are the same as in the baseline wherever the panel is unchanged, so a change in the causality check comes from the data. The report (standard output) goes to `runs/gaptest-<scenario>/reports/<name>.txt`, standard error to `<name>.txt.stderr` next to it, and the exit code to `<name>.exit`. Python is the same interpreter as in the official runs (WindowsApps Python 3.12.10). The folder `runs/gaptest-<scenario>/reports/` is made before the first run, because the audit writes the log record before the report and stops if the log's folder is missing.

```
python -m src.audit strategies/<name>.py --data data/gaptest/<scenario>/panel/panel_1h.parquet --holdout data/gaptest/<scenario>/period/panel_1h.parquet --n-random-cuts 60 --seed <baseline seed> --log runs/gaptest-<scenario>/log.jsonl
```

- S0 runs only `template.py`, because the start check stops the audit before any strategy code runs.
- R1, R2 and R3 run all 11 strategies.
- R4 runs the three Track 03 strategies and `template.py` as a control. The other strategies do not check the grid, and in R4 the cut changes only two rows of SUIUSDT at the start of the panel.

The runs go one after another, never at the same time as an official run. `python -m src.freeze check` runs before the first run and after the last, and the test stops if it fails.

## 7. What is recorded and compared

- For each strategy and scenario: exit code, whether it ran to a report or stopped and with what message, the verdict and which checks failed, `holdout_status`, the holdout Sharpe ratio with its interval, and the 5 bps full-panel and out-of-sample Sharpe ratios. Holdout and full-panel figures are read from `log.jsonl` (three decimals), the out-of-sample one and the DQS from the report (two decimals). A figure "to two decimals" is the log's figure rounded half away from zero. A bound on a change is checked on the figures as recorded, and a two-decimal change equal to the bound counts as not met.
- For S0, the standard error and the exit code of the audit, and whether the log has a record.
- The baseline is the dry run of December 5 on the unmodified files (`runs/dryrun-train` in the dry clone). In it `hongyu_zhu_strategy` is the one PASS, `leaky_example` has the status "leak", and every other strategy is REJECT with the status "ok". Its holdout intervals have half-widths from 4.8 to 10.4 (11.5 for `leaky_example`).
- The output of the continuation check for each scenario.

## 8. Expectations, fixed before any run of the audit

Each expectation is marked met or not met per strategy, from the figures of section 7.

1. S0. `src.audit` exits with code 2, prints "Error: holdout starts at 2026-08-28 16:00:00+00:00, expected 2026-08-28 15:00:00+00:00, one hour after the --data panel ends." and writes no log record.
2. R1 and R2. All 11 strategies run to a report with a FINAL VERDICT line and exit code 0 or 1, with no traceback in standard error. No report contains the word "crashed" and no holdout status is "error". This is the expectation with the least certainty, since the full stream has not been run.
3. R1 and R2. Every holdout status equals the baseline, `leaky_example` "leak" and every other strategy "ok". Every verdict equals the baseline, since the training panel and the seed are unchanged.
4. R1 and R2, for the 10 strategies other than `leaky_example`. In R1 every holdout Sharpe ratio moves by less than 0.43 from the baseline. In R2 `janice_leadlag` is −6.35 and `janice_gradual_catchup` +2.83 to two decimals, and every other strategy moves by less than 1. For `leaky_example` nothing is predicted beyond its status.
5. R3. DQS 99.93. Every verdict and holdout status equals the baseline, including the PASS of `hongyu_zhu_strategy`. For the strategies other than `janice_leadlag` and `janice_gradual_catchup`, the 5 bps full-panel and out-of-sample Sharpe ratios move by less than 0.05 and the holdout Sharpe ratio by less than 0.1. For those two, the filled hours of August 25 keep both from opening a new position until about 10:00 on September 1, so their figures move, by an amount not predicted here.
6. R4. The three Track 03 strategies are REJECT with "Strategy execution crashed" and the message of section 2, no holdout status, and exit code 1. `template.py` gives the baseline's verdict and the same holdout Sharpe ratio to three decimals, and its full-panel Sharpe ratio moves by less than 0.05.
7. The continuation check gives, for each scenario, the same error and warning lines as `continuation_before_runs.txt`.

## 9. Rules for after the runs

- Every result is reported, whether or not it matches the expectations.
- A strategy fails in a scenario when its report or record says it crashed (on the panel, on a prefix cut, on repeated execution or on the period), when the audit itself ends with a traceback, when its holdout status is "error", or when it gets a "leak" it did not have in the baseline. A verdict different from the baseline, in either direction, is reported as a change of verdict, with the checks that changed.
- When a strategy fails in R1, R2 or R3, it alone is rerun on files with one lettered gap of section 4 at a time. Those files are built by a new, dated script that reuses the deletions and the cleaner of `make_gaps.py` without changing it. The reruns are follow-ups and are labelled so.
- A scenario added after the forward data existed, for instance one copying a real gap of the forward period, is labelled as added after, with its reason.
- In the paper the test goes next to Section 8.6, as an addition outside the protocol, with the date, a pointer to this file, and section 5 summarised.

## 10. What the test cannot show

It uses one 360-hour period of training data and a handful of hand-placed gaps. It shows how the frozen code handles these gaps, not how often gaps occur or how a strategy would have traded through a real outage. It runs on the host, like the official runs.

## 11. Time

S0 takes a minute. R1, R2 and R3 take about 80 minutes each (the baseline took 78), and R4 about 10, so about four hours in all. They start after the official forward run has finished.

## 12. Records

`sha256.txt` in each scenario folder was written on Windows and has CRLF line ends. `sha256sum -c` reads them only after the line ends are converted, and then every hash matches. The SHA-256 of this file, of `make_gaps.py` and of `continuation_before_runs.txt` is taken when the design is final, before any forward file exists, and is kept with the run records.
