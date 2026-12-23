# Open Quant Sprint

Open Quant Sprint is a public research program run by the Whale Quant Research Syndicate. Volunteers write strategies and studies, and every strategy goes through the same open audit.

This repository holds the backtest and look-ahead audit harness for cross-sectional strategies on 20 Binance USD-M perpetuals (1h bars), with the merged work of Sprint 01 (Nov 9 - Dec 7, 2026).

**Status.** Sprint 01 is finished. The code is frozen at the tag [`sprint-01-freeze`](https://github.com/valiyevoktay-cmd/open-quant-sprint/tree/sprint-01-freeze), both official runs are published, and a working paper is in preparation.

Rules, timeline, verdict criteria: [`RULES.md`](RULES.md). Known gaps: [`LIMITATIONS.md`](LIMITATIONS.md). Changes: [`CHANGELOG.md`](CHANGELOG.md).

The audit catches common look-ahead mistakes; it is not secure against deliberate cheating, and a PASS is a hygiene check, not evidence of an edge (see [Audit](#audit)).

## Sprint 01 results

The audit ran on eleven strategy files, eight from participants and three reference files. All eight participant strategies passed the causality check, and the audit rejected the deliberately leaky reference file in both runs.

| Run | Period | PASS | REJECT | Records |
| --- | --- | --- | --- | --- |
| Nov 22, holdout | Sep 12 - Oct 18, 864 hours | 1 | 10 | [`tables.md`](runs/holdout-2026-11-22/tables.md), [reports](runs/holdout-2026-11-22/reports) |
| Dec 7, forward | Nov 22 - Dec 6, 360 hours | 0 | 11 | [`tables.md`](runs/forward-2026-12-07/tables.md), [reports](runs/forward-2026-12-07/reports) |

The one PASS of Nov 22, `hongyu_zhu_strategy`, failed the out-of-sample check on the longer panel of Dec 7. The Sharpe on the holdout and forward periods does not count towards the verdict. Both periods are short, so its intervals are wide.

A separate [gap test](runs/gaptest-2026-12-08/README.md) of Dec 8 shows what the strategies do when hours are missing. It is not an official run.

### Tracks

| Track | Topic | Contributor | Merged PRs |
| --- | --- | --- | --- |
| [01](https://github.com/valiyevoktay-cmd/open-quant-sprint/issues/1) | Data and CI checks | [EBoiSha](https://github.com/EBoiSha) | [#11](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/11), [#12](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/12), [#32](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/32), [#33](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/33), [#34](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/34), [#35](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/35) |
| [02](https://github.com/valiyevoktay-cmd/open-quant-sprint/issues/2) | Rolling statistics that stay correct | [CaetanoPauloGarelli](https://github.com/CaetanoPauloGarelli) | [#24](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/24), [#50](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/50) |
| [03](https://github.com/valiyevoktay-cmd/open-quant-sprint/issues/3) | BTC/ETH order-flow shocks and altcoins | [janicejzyh](https://github.com/janicejzyh) | [#13](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/13), [#45](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/45) |
| [04](https://github.com/valiyevoktay-cmd/open-quant-sprint/issues/4) | Funding-rate carry after fees | [arnavpopley](https://github.com/arnavpopley) | [#18](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/18), [#31](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/31) |
| [05](https://github.com/valiyevoktay-cmd/open-quant-sprint/issues/5) | Average trade size and informed flow | [DhmalTPS](https://github.com/DhmalTPS) | [#30](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/30), [#44](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/44) |
| [06](https://github.com/valiyevoktay-cmd/open-quant-sprint/issues/6) | Portfolio construction | no submission | - |
| [07](https://github.com/valiyevoktay-cmd/open-quant-sprint/issues/7) | When in the hour the price moved | [casafeng](https://github.com/casafeng) | [#8](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/8), [#9](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/9) |
| [08](https://github.com/valiyevoktay-cmd/open-quant-sprint/issues/14) | Number of trials behind a Sharpe | [cmn92](https://github.com/cmn92) | [#22](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/22), [#36](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/36) |
| [09](https://github.com/valiyevoktay-cmd/open-quant-sprint/issues/15) | Pair cointegration out of sample | [JATINKOTHARY](https://github.com/JATINKOTHARY) | [#23](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/23), [#48](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/48) |
| [09, replication](https://github.com/valiyevoktay-cmd/open-quant-sprint/issues/15) | Independent version of Part 1 | [darshsinghvi](https://github.com/darshsinghvi) | [#52](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/52) |
| [10](https://github.com/valiyevoktay-cmd/open-quant-sprint/issues/16) | Factor structure and signal regimes | [vincentx20072](https://github.com/vincentx20072) | [#38](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/38), [#51](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/51) |
| [11](https://github.com/valiyevoktay-cmd/open-quant-sprint/issues/17) | Momentum or reversal, one hour to one week | [Arhy-hub](https://github.com/Arhy-hub) | [#39](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/39), [#47](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/47) |
| [12](https://github.com/valiyevoktay-cmd/open-quant-sprint/issues/19) | Clock effects in returns and activity | [Hongyu-Zhu-2005](https://github.com/Hongyu-Zhu-2005) | [#28](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/28), [#29](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/29) |
| [13](https://github.com/valiyevoktay-cmd/open-quant-sprint/issues/20) | Abnormally high volume | [ch4oui](https://github.com/ch4oui) | [#25](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/25), [#40](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/40) |
| [14](https://github.com/valiyevoktay-cmd/open-quant-sprint/issues/21) | Trade size, impact and flat fees | [mask123123](https://github.com/mask123123) | [#27](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/27), [#42](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/42) |

Outside the tracks, Hongyu-Zhu-2005 also contributed the extra strategy in [#26](https://github.com/valiyevoktay-cmd/open-quant-sprint/pull/26).

## Why it is public

Everything here is open: the harness, the data pipeline, every strategy and every audit report. The
idea is that each participant leaves the sprint with work anyone can check, not a screenshot of a
backtest.

- Your strategy and features stay yours: your own files, a PR under your name, and the audit
  scorecard in CI and in the final report.
- Anyone can clone the repository, rerun your audit and get the same numbers. That is the part worth
  linking on a CV or walking through in an interview.
- Contributors with a merged PR are co-authors of the working paper ([`RULES.md`](RULES.md#co-authorship-of-the-working-paper)).
- The code is MIT, so you can reuse what you wrote here anywhere, and so can everyone else.

Be straight about what a result means. A PASS says the strategy is causal, reproducible and positive
after costs on this panel; it does not prove an edge. A REJECT with a clear write-up of why the idea
failed counts just as much, and usually makes for a better conversation.

What you push is public right away: branches, forks and draft PRs alike (GitHub has no private forks
of a public repository). If you want to keep an idea to yourself for a while, work locally first. The
code freeze of Sprint 01 was on Nov 21, 23:59 UTC.

## Quick start

Requires Python 3.11+. The lock file pins exact versions, so use a fresh virtual environment rather
than your global Python.

```bash
git clone https://github.com/valiyevoktay-cmd/open-quant-sprint
cd open-quant-sprint
python -m venv .venv                              # then .venv\Scripts\activate on Windows, source .venv/bin/activate elsewhere
pip install -r requirements.lock                  # exact versions used by CI, about 2 min
pip install -e . --no-deps
python -m pytest -q                               # expected: all tests pass, about 2 min
python -m src.audit strategies/baseline_flow.py   # expected: FINAL VERDICT: [REJECT], about 1 min
```

The baseline is expected to fail: see [Reference strategies](#reference-strategies).

## Repository layout

| Path | Contents |
| --- | --- |
| `data/train_1h.parquet` | Training panel, 297,420 rows |
| `data/build_dataset.py` | Binance REST download, cleaning, train/holdout split |
| `src/audit.py` | Audit CLI and verdict |
| `src/backtest.py` | Vectorized backtest: fills, fees, funding |
| `src/sandbox.py` | Runs each strategy call in a separate process, optionally in a Docker container (`--container`) |
| `src/freeze.py` | Code freeze record: SHA-256 of strategies and harness (`write`, `check`) |
| `Dockerfile` | Optional sandbox image for `--container`: harness and pinned dependencies, no data |
| `src/features.py` | Shared causal features |
| `src/contrib/<name>.py` | Activation-PR features, one file per contributor |
| `src/stats.py` | IC, Deflated Sharpe, bootstrap intervals |
| `src/quality.py`, `src/schema.py` | Data quality score, column schema |
| `strategies/` | Strategy files, one `compute_weights` each |
| `tests/` | Pytest suite and reference fixtures |
| `research/`, `research_plans/` | Track 03 notebooks, scripts, audits and plans |
| `runs/` | Records of the official runs and of the gap test |
| `benchmarks/freeze.txt` | SHA-256 of the frozen files, checked with `python -m src.freeze check` |

## Dataset

- 20 symbols, 1h bars, open times 2025-01-01 00:00 to 2026-09-12 14:00 UTC (14,871 hours).
- Columns: `timestamp` (bar open, UTC), `symbol`, `open`, `high`, `low`, `close`, `volume`, `quote_volume`, `taker_buy_quote_volume`, `trades`, `funding_rate`.
- `funding_rate` is non-zero only at 00:00, 08:00, 16:00 UTC.
- The file in the repository is the reference dataset. Rebuild only to check it:
  `python -m data.build_dataset --start 2025-01-01T00:00 --end 2026-09-12T15:00 --holdout-frac 0 --out-dir data/rebuild`
- The holdout (Sep 12 - Oct 18, 2026) is not in the repository.
- Offline synthetic panel: `python -m data.build_dataset --synthetic` (written to `data/synthetic/`).

## Writing a strategy

`strategies/<name>.py`:

```python
import pandas as pd

def compute_weights(df: pd.DataFrame) -> pd.Series:
    # df: 11 columns above, sorted by (timestamp, symbol).
    # Return weights aligned with df.index. Gross exposure is scaled to sum(|w|) <= 1 per timestamp.
    ...
```

- The weight at a row may use only rows with the same or earlier `timestamp`.
- Use only the `df` argument: no files, network, environment, or state kept between calls.
- No imports of `src.audit`, `src.backtest`, `src.sandbox`.
- Same input, same output.
- Start from `strategies/template.py`. Shared features: `src/features.py`.

Workflow:

```bash
git checkout -b feat/<name>
python -m src.audit strategies/<name>.py
git remote add fork https://github.com/<you>/open-quant-sprint   # once, after forking on GitHub
git push fork feat/<name>       # open a PR from your fork; in Sprint 01 strategy PRs were not merged before Nov 9
```

No invitation or write access is needed: fork the repository on GitHub (the Fork button) and open
the PR from your fork. Until you have a merged PR, each CI run waits for the maintainer to approve it;
after that CI starts on its own.

CI runs the test suite and audits every strategy file added, changed or renamed in the PR. Only your files under `strategies/` and `src/contrib/` are taken from the PR; everything else comes from `main`. CI is a convenience: the official verdict is the maintainer's run described in `RULES.md`.

## Audit

`python -m src.audit strategies/<name>.py` prints a report and exits with 0 on PASS, 1 on REJECT.

| Check | PASS when |
| --- | --- |
| Causality | Weights on prefixes (last full bar, 40, 65, 85, 95, 99 % and 8 random cuts with a fresh seed) equal full-panel weights within 1e-9; repeated run identical; not all zero |
| Data quality | DQS >= 80 |
| Net Sharpe, 5 bps | > 0 on the full panel and on the last 30 % (after a 24h embargo) |
| Lag test | One extra hour of delay keeps Sharpe > 0 |
| Null check | Mean Sharpe over 200 daily-block permutations of returns within +-0.75 |
| Wick check | <= 20 % of positive gross PnL from bars right after liquidation wicks |
| Holdout (maintainer only) | Bar-by-bar weights equal one-shot weights; no crash. Sharpe is reported, not gated |

Fills: signal on the close of bar t, filled at that close. Costs: flat grid 0, 3, 5, 10 bps plus a tiered row (BTC/ETH 5, six least liquid 10, others 7). Funding is charged on the position held across settlement. Every Sharpe has a 95 % block-bootstrap interval: about +-1.5 on this panel, +-6 on the holdout, +-9 on the forward period.

PASS means causal on the tested cuts, reproducible and positive after costs. It is not evidence of an edge: 7 % of random combinations of standard features pass, none with an interval above zero.

The report prints the causality seed. `--seed <n>` reproduces a run; `--n-random-cuts <k>` tests more cuts (the official run uses 60).

Block [13] lists code patterns for manual review. It does not affect the verdict and is easy to evade; every strategy is also read by hand.

## Reference strategies

Verdicts on the full training panel at 5 bps.

| File | Purpose | Sharpe | Verdict |
| --- | --- | --- | --- |
| `baseline_flow.py` | Taker flow + breakout + funding. Designed on the last 144 days, where it scored +3.15 | -1.53 | REJECT |
| `template.py` | Starting point: 24h momentum with deadband | -0.54 | REJECT |
| `leaky_example.py` | Deliberate look-ahead, to show the causality check | -9.21 | REJECT (causality) |

## Common failures

| Report line | Usual cause | Fix |
| --- | --- | --- |
| `[2] ... Look-ahead leak detected` | Full-sample `mean()`/`std()`, `shift(-k)`, `rolling(center=True)` | Rolling or expanding windows only |
| `[2] ... Non-deterministic` | Unseeded randomness | Fix the seed or remove it |
| `[2] ... crashed: FileNotFoundError` | Strategy reads a file | Use only `df` |
| Sharpe at 5 bps <= 0 | Turnover too high | `rebalance_deadband`, slower smoothing |
| `[7] ... FAIL` | Signal decays within an hour | Longer horizon, slower features |
| `[8] ... FAIL` | Sharpe comes from a static tilt | Centre weights per timestamp |
| `[10] ... FAIL` | PnL from wick bars | Skip entries after extreme range bars |

## Limits of the model

- No order book, queue position or market impact; flat taker fees.
- Returns use the last price; exchange funding and margin use the mark price.
- The 20 symbols were chosen in 2026 among contracts liquid today (survivorship).
- Limits of the audit itself: [`LIMITATIONS.md`](LIMITATIONS.md).

## Citation

To cite the code, use [`CITATION.cff`](CITATION.cff), or the "Cite this repository" button on GitHub.

## License

Code: MIT ([`LICENSE`](LICENSE)). Market data in `data/`: see [`NOTICE.md`](NOTICE.md).
