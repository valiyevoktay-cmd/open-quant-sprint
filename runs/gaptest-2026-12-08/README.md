# Gap test of December 8, 2026

This is not an official run. Like the studies of Section 3 of the paper, it sits outside the sprint's registered protocol and cannot change any official result. We ran the frozen audit of the tag `sprint-01-freeze` (186a4af) on the dry-run split of the training panel, cut gaps into the files, and recorded what each strategy did. Section 8.6 of the paper reports it.

## What is here

The folder `design/` holds the files written for the test.

- `design.md` gives the design and the expectations. We wrote it on December 7, before the forward data existed. `design_sha256.txt` keeps its SHA-256 from before the runs, and the last section below says how the published copy differs.
- `make_gaps.py` built the gap files, and `continuation_before_runs.txt` is the continuation check on them, run before any audit.
- `run_gaptest.ps1` ran the test. It was written after the forward run and before any gap-test audit, with its hash in `run_gaptest_sha256.txt`.
- `results-2026-12-08.md` sets every result against the expectations. Its section 1a gives the order of events before the runs.
- `addendum-2026-12-08.md` covers the follow-up that section 9 of the design asks for, a rerun of `janice_leadlag` alone, written after the test. Its files came from `make_followup_gaps_2026-12-08.py` (output in `make_followup_output.txt`), `run_followup_2026-12-08.ps1` ran it, and `addendum_sha256.txt` keeps the hashes taken first.

The folder `records/` has the run folders exactly as the runners left them.

- `dryrun-train` is the baseline, the dry run of December 5 on the unmodified split.
- Each `gaptest-<scenario>` and `gaptest-followup-<scenario>` belongs to one scenario.
- Both `-common` folders keep run logs, the interpreter version and freeze checks.

The results file names these folders by their path on the test machine, `D:\oqs-dryrun\runs\<folder>`.

As with the official runs, the data files are not published. Reports, `log.jsonl` and the continuation checks carry their hashes. The dry-run split is cut from `data/train_1h.parquet` of the tag at the hours in section 3 of the design, and the two scripts make the gap files from it. Check a rebuilt file by its content, not by its hash.

## Hashes and the published copies

Four files appear exactly as hashed. They are `continuation_before_runs.txt`, `run_gaptest.ps1`, `addendum-2026-12-08.md` and `run_followup_2026-12-08.ps1`.

Three others differ in one line each. In `make_gaps.py` and `make_followup_gaps_2026-12-08.py` the changed line is line 4 of the docstring. It gave the run command with a local folder path, which now reads `<folder of this file>`, and the code is the same. In `design.md` it is the first sentence of the second point of section 5. That sentence now reads "Between about 00:23 and 00:31 UTC a separate read-only audit of this design ran these probes." Nothing else in the design changed.

So the hashes in `design_sha256.txt` and `addendum_sha256.txt`, taken before the runs, do not match these three copies. The copies here have the following SHA-256 values.

```
00287dc21d3456edbbf88be7b2de55baa0e6c27b27e25e1b8011b4653f34d3e9  design.md
487a354716aca1a6f426d5bc9f2a8eeac8a1322649f449fd518ba75e0681c190  make_gaps.py
44187e06cd9eeb76e0c78097bb6a6c5dcb16a335348856f25a27766d70c08071  make_followup_gaps_2026-12-08.py
```

`design_sha256.txt` also lists three working files that stay unpublished, the plan of the forward run, a planning note for Section 6 of the paper and a small counting script. That script's output is `zero_volume.txt` in `runs/forward-2026-12-07/`.

Times are UTC throughout. The order of events rests on file times and logs on the machine that ran the test. None of these files was committed before the runs.
