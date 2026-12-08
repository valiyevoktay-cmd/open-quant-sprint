"""Follow-up of December 8, 2026 (addendum-2026-12-08.md). Run from the dry clone:

    cd D:/oqs-dryrun
    python "<folder of this file>/make_followup_gaps_2026-12-08.py"

Builds the five R1 scenarios with one lettered gap each (R1a, R1b, R1c, R1i, R1j) for the rerun that
section 9 of design.md asks for. It imports make_gaps.py and reuses its deletions, its cleaner and its
writer without changing it. The panel is the unmodified dry-run panel, copied as it is.
"""
from __future__ import annotations

import importlib.util
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("make_gaps", HERE / "make_gaps.py")
mg = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mg)

import pandas as pd  # noqa: E402

# The deletions of R1 in make_gaps.py, lines 116-120, one at a time.
GAPS = {
    "R1a": ("2026-09-01 10:00", "2026-09-01 12:00", "DOGEUSDT", 7200, 3, "2026-08-28 15:00"),
    "R1b": ("2026-09-03 05:00", "2026-09-03 10:00", "SOLUSDT", 7197, 3, "2026-08-28 15:00"),
    "R1c": ("2026-09-09 15:00", "2026-09-09 16:00", "BTCUSDT", 7200, 2, "2026-08-28 15:00"),
    "R1i": ("2026-08-28 15:00", "2026-08-28 16:00", "ETHUSDT", 7198, 0, "2026-08-28 15:00"),
    "R1j": ("2026-09-12 13:00", "2026-09-12 14:00", "BNBUSDT", 7200, 2, "2026-08-28 15:00"),
}


def main() -> None:
    panel = pd.read_parquet(mg.PANEL)
    period = pd.read_parquet(mg.PERIOD)
    if not mg.same(mg.clean(period), mg.enforce_schema(period)):
        sys.exit("STOP: the cleaner changes the unmodified period file")
    print("cleaner leaves the unmodified period file unchanged; panel rows", len(panel))
    for name, (a, b, sym, rows, n_filled, first) in GAPS.items():
        df = mg.clean(mg.drop(period, mg.hours(a, b), [sym]))
        mg.report(f"{name} period", df, 360, rows, n_filled, first, "2026-09-12 14:00")
        mg.write(name, mg.PANEL, df)
    for name in GAPS:
        print((mg.OUT / name / "sha256.txt").read_text(encoding="ascii"), end="")


if __name__ == "__main__":
    main()
