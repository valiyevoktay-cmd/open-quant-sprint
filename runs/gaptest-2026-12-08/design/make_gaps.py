"""Build the gap files of the gap test from the dry-run split. Run from the dry clone:

    cd D:/oqs-dryrun
    python "<folder of this file>/make_gaps.py"

It reads data/dryrun/panel/panel_1h.parquet and data/dryrun/period/panel_1h.parquet,
deletes rows, passes the result through the builder's own cleaner and writes
data/gaptest/<scenario>/{panel,period}/panel_1h.parquet with a sha256.txt.
It stops if the cleaner changes an unmodified file, or if a size differs from design.md.
"""
from __future__ import annotations

import hashlib
import shutil
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path.cwd()))
from src.quality import autoclean_market_data  # noqa: E402
from src.schema import enforce_schema  # noqa: E402

PANEL = Path("data/dryrun/panel/panel_1h.parquet")
PERIOD = Path("data/dryrun/period/panel_1h.parquet")
OUT = Path("data/gaptest")


def ts(s: str) -> pd.Timestamp:
    return pd.Timestamp(s, tz="UTC")


def hours(a: str, b: str) -> pd.DatetimeIndex:
    return pd.date_range(ts(a), ts(b), freq="1h")


def clean(df: pd.DataFrame) -> pd.DataFrame:
    """What the builder does to a downloaded file (data/build_dataset.py, lines 232 and 242)."""
    out = enforce_schema(autoclean_market_data(df))
    return out.sort_values(["timestamp", "symbol"]).reset_index(drop=True)


def same(a: pd.DataFrame, b: pd.DataFrame) -> bool:
    a = a.sort_values(["timestamp", "symbol"]).reset_index(drop=True)
    b = b.sort_values(["timestamp", "symbol"]).reset_index(drop=True)
    return a.shape == b.shape and a.equals(b[a.columns])


def drop(df: pd.DataFrame, when: pd.DatetimeIndex, symbols: list[str] | None) -> pd.DataFrame:
    hit = df["timestamp"].isin(when)
    if symbols is not None:
        hit &= df["symbol"].isin(symbols)
    assert hit.sum() == len(when) * (len(symbols) if symbols else df["symbol"].nunique()), "rows to delete not all there"
    return df.loc[~hit]


def filled(df: pd.DataFrame) -> int:
    return int((df["volume"] == 0).sum())


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def write(name: str, panel, period) -> None:
    """A frame is written as parquet; a Path (an unmodified file) is copied as it is.

    A scenario whose folder exists is not written again: its recorded hashes are checked instead.
    """
    if (OUT / name).exists():
        for line in (OUT / name / "sha256.txt").read_text(encoding="ascii").splitlines():
            h, path = line.split(maxsplit=1)
            if sha(Path(path)) != h:
                sys.exit(f"STOP: {path} does not match its recorded hash")
        print(f"{name}: exists, recorded hashes match")
        return
    lines = []
    for part, df in (("panel", panel), ("period", period)):
        p = OUT / name / part / "panel_1h.parquet"
        p.parent.mkdir(parents=True, exist_ok=False)
        if isinstance(df, Path):
            shutil.copyfile(df, p)
        else:
            df.to_parquet(p, index=False)
        lines.append(f"{sha(p)}  {p.as_posix()}")
    (OUT / name / "sha256.txt").write_text("\n".join(lines) + "\n", encoding="ascii")


def report(name: str, df: pd.DataFrame, n_ts: int, n_rows: int, n_filled: int, first: str, last: str) -> None:
    got = (df["timestamp"].nunique(), len(df), filled(df), df["timestamp"].min(), df["timestamp"].max())
    want = (n_ts, n_rows, n_filled, ts(first), ts(last))
    print(f"{name}: timestamps {got[0]}, rows {got[1]}, zero-volume rows {got[2]}, {got[3]:%Y-%m-%d %H:%M} to {got[4]:%Y-%m-%d %H:%M}")
    if got != want:
        sys.exit(f"STOP: {name} differs from design.md, expected {want}")


def main() -> None:
    panel = pd.read_parquet(PANEL)
    period = pd.read_parquet(PERIOD)
    syms = sorted(period["symbol"].unique())
    print("symbols", len(syms), syms)
    print("zero-volume rows before: panel", filled(panel), "period", filled(period))

    # The cleaner must leave the unmodified files as they are.
    cp, cq = clean(panel), clean(period)
    if not (same(cp, enforce_schema(panel)) and same(cq, enforce_schema(period))):
        sys.exit("STOP: the cleaner changes the unmodified files")
    print("cleaner leaves both unmodified files unchanged")

    # S0. The first period hour is missing for every symbol.
    s0 = clean(drop(period, hours("2026-08-28 15:00", "2026-08-28 15:00"), None))
    report("S0 period", s0, 359, 7180, 0, "2026-08-28 16:00", "2026-09-12 14:00")

    # R1. Period gaps, one symbol at a time.
    r1 = period
    r1 = drop(r1, hours("2026-09-01 10:00", "2026-09-01 12:00"), ["DOGEUSDT"])  # (a)
    r1 = drop(r1, hours("2026-09-03 05:00", "2026-09-03 10:00"), ["SOLUSDT"])  # (b)
    r1 = drop(r1, hours("2026-09-09 15:00", "2026-09-09 16:00"), ["BTCUSDT"])  # (c)
    r1 = drop(r1, hours("2026-08-28 15:00", "2026-08-28 16:00"), ["ETHUSDT"])  # (i)
    r1 = drop(r1, hours("2026-09-12 13:00", "2026-09-12 14:00"), ["BNBUSDT"])  # (j)
    r1 = clean(r1)
    report("R1 period", r1, 360, 7195, 10, "2026-08-28 15:00", "2026-09-12 14:00")

    # R2. Period gaps for every symbol.
    r2 = period
    r2 = drop(r2, hours("2026-08-31 12:00", "2026-08-31 12:00"), None)  # (d)
    r2 = drop(r2, hours("2026-09-06 22:00", "2026-09-07 03:00"), None)  # (e)
    r2 = drop(r2, hours("2026-09-12 13:00", "2026-09-12 14:00"), None)  # (f)
    r2 = clean(r2)
    report("R2 period", r2, 355, 7100, 80, "2026-08-28 15:00", "2026-09-12 12:00")

    # R3. Panel gaps, period clean.
    r3 = panel
    r3 = drop(r3, hours("2026-08-20 03:00", "2026-08-20 08:00"), ["XRPUSDT"])  # (g)
    r3 = drop(r3, hours("2026-08-25 09:00", "2026-08-25 10:00"), None)  # (h)
    r3 = clean(r3)
    n_panel_ts = panel["timestamp"].nunique()
    report("R3 panel", r3, n_panel_ts, len(panel) - 3, filled(panel) + 43, "2025-01-01 00:00", "2026-08-28 14:00")

    # R4. A symbol starts late in the panel, period clean (added after the design audit, before the forward data).
    r4 = clean(drop(panel, hours("2025-01-01 00:00", "2025-01-01 01:00"), ["SUIUSDT"]))  # (k)
    report("R4 panel", r4, n_panel_ts, len(panel) - 2, filled(panel), "2025-01-01 00:00", "2026-08-28 14:00")
    sui_first = r4.loc[r4["symbol"] == "SUIUSDT", "timestamp"].min()
    print(f"  SUIUSDT first bar in R4 panel: {sui_first:%Y-%m-%d %H:%M}")
    if sui_first != ts("2025-01-01 02:00"):
        sys.exit("STOP: R4 differs from design.md")

    # Spot checks of what the cleaner left, by hour.
    def cell(df, sym, t):
        row = df[(df["symbol"] == sym) & (df["timestamp"] == ts(t))]
        return "missing" if row.empty else ("filled" if row["volume"].iloc[0] == 0 else "bar")
    for df, sym, t in [(r1, "SOLUSDT", "2026-09-03 07:00"), (r1, "SOLUSDT", "2026-09-03 08:00"),
                       (r1, "ETHUSDT", "2026-08-28 16:00"), (r1, "ETHUSDT", "2026-08-28 17:00"),
                       (r1, "BNBUSDT", "2026-09-12 14:00"), (r2, "BTCUSDT", "2026-09-07 00:00"),
                       (r2, "BTCUSDT", "2026-09-07 01:00"), (r3, "XRPUSDT", "2026-08-20 05:00"),
                       (r3, "XRPUSDT", "2026-08-20 06:00")]:
        print(f"  {sym} {t}: {cell(df, sym, t)}")

    write("S0", PANEL, s0)
    write("R1", PANEL, r1)
    write("R2", PANEL, r2)
    write("R3", r3, PERIOD)
    write("R4", r4, PERIOD)
    for name in ("S0", "R1", "R2", "R3", "R4"):
        print((OUT / name / "sha256.txt").read_text(encoding="ascii"), end="")


if __name__ == "__main__":
    main()
