# PB7119 — root cause 1 built on branch pb7119-flow-figures: the health line asks flow_numbers for its two figures

**What landed.** `lane_health.flow_figures(cdir, now)` asks each figure's owner at every print
(DESIGN-landing-pipeline.md section 10):
- trains with no outcome per 100 built: `flow_numbers.train_figures` over the line's own window (`WINDOW_DAYS`, 7 days),
  over the trains of every lane, the call `flow_numbers.measure` makes for its sixth number;
- notes on two branches: `flow_numbers.kept_duplicates`, the last full reading of duplicate work, with its age on the line
  (`(3 h old)`). The full reading is half a minute of git, so only `python scripts/orchestrator/flow_numbers.py` takes it.

A figure its owner cannot measure prints its words, then `flow_numbers.why_unmeasured` (`UNMEASURED` and the owner's
reason in brackets), never a bare `UNMEASURED` and never a number. `why_unmeasured` is the one wording of an unmeasured
figure: the report, `--brief` (the session probe's `flow :` line) and the health line print it, on one line. It was the
report's private `_why`; `brief_line` printed a bare `UNMEASURED` for every figure it could not measure, and a reason that
spans lines (git's own stderr in `git log of main failed (...)`) would have split the brief line, so the function joins a
reason's lines. `FLOW_CACHE` and `FLOW_KEYS`, the reader's own file shape, are deleted. The window is one
constant: `account_health`'s default and the `7d` of the line read it too.

`kept_duplicates` is new in `flow_numbers.py` and is the one reader of `<coord>/flow-numbers-duplicates.json`:
`duplicate_reading`'s `kept_only` branch calls it, so `measure` and `--brief` read the figure the way the health line does.
A kept file that cannot be read (not JSON, no `at` or `duplicate_work`, an `at` that is no time) is UNMEASURED naming the
file; before, it raised out of `--brief`.

**Cost (the brief's item 3), measured read only on `E:\COBOL-coord`.** `train_figures` 0.004 to 0.037 s (786 and 8 retired
events and 1 journal); `kept_duplicates` under 1 ms; importing `flow_numbers` 0.10 to 0.19 s once per process (0.59 s on the first, cold run). Inside
`lines()`, `flow_figures` is 0.196 s cold and 0.005 to 0.017 s warm of a 0.7 to 2.1 s line, which the host's load sets.
Neither call approaches a second, so the line asks them directly and keeps nothing of its own.

**Witnesses** (`scripts/selftests/orchestrator/lane_health/test_lane_health.py`; each fails on the health line before this
change, which printed the bare `UNMEASURED` in every one; control: the old `lane_health.py` over the new tests, 4 cases and 8
expectations FAIL):
- `case_010_a_healthy_lane_prints_one_plain_line`: ten finished trains are `0.0`; no kept reading prints the owner's reason;
  a reading kept through `duplicate_reading` prints `0 notes on two branches (3 h old)` and the line stays plain.
- `case_020_each_threshold_prints_its_stop_and_subject`: beside the stops, the parked train is 1 of 7 built, `14.3`.
- `case_080_the_flow_figures_are_asked_of_their_owner_over_what_its_writers_write`: journals of two lanes (one train built
  6.9 days before the line and one 7.1 days before it, which pins the window) and a reading kept over two reports of one note
  print `33.3 trains with no outcome per 100 built · 1 notes on two branches (3 h old)` on both lanes' lines, and
  `flow_numbers.measure`'s brief reading of the directory gives 33.3, 1 and 3.0.
- `case_085_a_figure_its_owner_cannot_measure_prints_the_owners_reason_never_a_number`: no train record and no reading kept,
  no train built in the window, and a reading that is not JSON each print the owner's own reason.
- `case_040_the_trains_older_than_the_journals_are_trains_of_the_window`: its retired record is planted with the `at` stamp
  the retired writer put on every line (all 794 live lines carry one), as the line now reads it through `train_figures`.
- `scripts/selftests/orchestrator/flow_numbers/test_flow_numbers.py` `case_092_the_kept_duplicate_reading_is_read_one_way_by_the_brief_line_and_the_health_line`:
  no reading kept, the reading `duplicate_reading` keeps (1 note, 3.0 hours old), `duplicate_reading(kept_only)` and
  `measure`'s brief reading equal to `kept_duplicates`, and four unreadable files answered with the file's name.
- `case_093_an_unmeasured_figure_is_worded_by_one_function_in_the_report_the_brief_line_and_the_health_line`: a directory
  with no record and a git that fails with two lines leaves all seven figures UNMEASURED; the brief line is one line, each
  figure is its label and `why_unmeasured`, none is a bare `UNMEASURED`, and the report words the same figures the same way.
  Control: with `brief_line` printing the bare word again, 3 expectations FAIL (all seven figures, the bare count, git's
  reason missing). `test_lane_health.py` case_085 now expects the health line's text to be the words and `why_unmeasured`.

**Acceptance (read only, `E:\COBOL-coord`).** Before: `UNMEASURED trains with no outcome per 100 built · UNMEASURED notes on
two branches` on both lanes. After, `python scripts/orchestrator/lane_health.py` from this worktree:
`10.8 trains with no outcome per 100 built · notes on two branches UNMEASURED (no full reading yet: run `python
scripts/orchestrator/flow_numbers.py`)` on both lanes, and `flow_numbers.py --brief` over the same directory reads 11 for
the trains figure.

**Left: nothing of this note. Two findings that are no part of it:**
- Nothing takes the full duplicate-work reading on a schedule, and the coordination directory holds none: the last full run
  wrote `flow-numbers.json` on 2026-12-10, before the duplicates cache existed. The notes-on-two-branches figure reads its
  reason above until a person runs `python scripts/orchestrator/flow_numbers.py` once (about a minute: the planner, then the
  half minute of git). A loop that takes it daily would give the line a number for good.
- No threshold exists for either figure. Section 10's table said "past its threshold there", but `flow_numbers.py` and
  `model_rules.json` `lane_health` define none, so no ⛔ has ever named them; the row now says so. A ⛔ rule needs a decision
  on the numbers first (the W7 acceptance names 22 to 0 trains with no outcome per 100 built).

**Sites:**
- `scripts/orchestrator/lane_health.py` (`WINDOW_DAYS`, `FLOW_TRAINS`, `FLOW_DUPLICATES`, `flow_figures`, `lines`, `account_health`);
- `scripts/orchestrator/flow_numbers.py` (`kept_duplicates`, `duplicate_reading`, `why_unmeasured`, `brief_line`);
- `scripts/selftests/orchestrator/lane_health/test_lane_health.py` (`_keep_duplicates`, `_retired`, cases 010, 020, 070, 075);
- `scripts/selftests/orchestrator/flow_numbers/test_flow_numbers.py` (cases 092, 093);
- `docs/rearchitecture/DESIGN-landing-pipeline.md` (section 10), `docs/rearchitecture/DESIGN-orchestrator-loop.md` (section 18).
