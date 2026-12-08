# Gap test of December 8, 2026

This is not an official run. Like the studies of Section 3 of the paper, it was not part of the sprint's registered protocol and cannot change any official result. It runs the frozen audit of the tag `sprint-01-freeze` (186a4af) on the dry-run split of the training panel, with gaps cut into the files, and records what each strategy does. The paper reports it in Section 8.6.

## What is here

- `design/design.md` is the design and the expectations, written on December 7 before the forward data existed. Its SHA-256 is in `design/design_sha256.txt`.
- `design/make_gaps.py` built the gap files, and `design/continuation_before_runs.txt` holds the continuation check on them before any run.
- `design/run_gaptest.ps1` ran the test. It was written after the forward run and before any gap-test audit, and its SHA-256 is in `design/run_gaptest_sha256.txt`.
- `design/results-2026-12-08.md` gives every result against the expectations, with the order of events before the runs in its section 1a.
- `design/addendum-2026-12-08.md` is the follow-up that section 9 of the design asks for, a rerun of `janice_leadlag` alone, written after the test. `design/make_followup_gaps_2026-12-08.py` built its files, `design/make_followup_output.txt` holds its output, `design/run_followup_2026-12-08.ps1` ran it, and `design/addendum_sha256.txt` holds the hashes taken before the follow-up runs.
- `records/` holds the run folders as the runners wrote them. `records/dryrun-train` is the baseline, the dry run of December 5 on the unmodified split. `records/gaptest-<scenario>` and `records/gaptest-followup-<scenario>` are the test and the follow-up, and the two `-common` folders hold the run logs, the interpreter version and the freeze checks. The results file names these folders by their place on the machine, `D:\oqs-dryrun\runs\<folder>`.

The data files are not published, as for the official runs. Their hashes are in the reports, in `log.jsonl` and in the continuation checks. The dry-run split is cut from `data/train_1h.parquet` of the tag at the hours given in section 3 of the design, and the two scripts make the gap files from it. A rebuilt file should be checked by its content, not by its hash.

## Hashes and the published copies

`design.md`, `continuation_before_runs.txt`, `run_gaptest.ps1`, `addendum-2026-12-08.md` and `run_followup_2026-12-08.ps1` are published as they were hashed.

`make_gaps.py` and `make_followup_gaps_2026-12-08.py` differ from the hashed files in one line each, line 4 of the docstring, which gave the run command with a local folder path. In the published copies that path reads `<folder of this file>`. The code is the same. The hashes in `design_sha256.txt` and `addendum_sha256.txt` are those of the files with the original path, so they do not match the published copies. The published copies have these SHA-256 values.

```
487a354716aca1a6f426d5bc9f2a8eeac8a1322649f449fd518ba75e0681c190  make_gaps.py
44187e06cd9eeb76e0c78097bb6a6c5dcb16a335348856f25a27766d70c08071  make_followup_gaps_2026-12-08.py
```

`design_sha256.txt` also lists the plan of the forward run, a planning note for Section 6 of the paper and a small counting script. These were working files and are not published. The output of the counting script is `zero_volume.txt` in `runs/forward-2026-12-07/`.

All times in these files are UTC. The order of events rests on file times and logs on the machine that ran the test. None of these files was committed before the runs.
