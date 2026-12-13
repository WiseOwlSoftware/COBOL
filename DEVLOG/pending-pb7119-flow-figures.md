## The lanes' health line asks flow_numbers.py for its two figures, and prints the owner's reason when it cannot (PB7119)

The health line printed `UNMEASURED trains with no outcome per 100 built · UNMEASURED notes on two branches` on every line
of both lanes, whatever the coordination directory held. It read the two figures from a section layout of
`flow-numbers.json` that `flow_numbers.py` never writes: that file holds the waiting share alone, the duplicate-work
reading lives in `flow-numbers-duplicates.json`, and the trains figure is kept nowhere. The line's self-test planted the two
sections by hand, so it passed against a file no writer produces.

**The fix.** `lane_health.flow_figures(cdir, now)` asks each owner at every print:
- trains with no outcome per 100 built from `flow_numbers.train_figures`, over the line's own 7 days and the trains of both
  lanes (the call `flow_numbers.measure` makes);
- notes on two branches from the new `flow_numbers.kept_duplicates`, the last full reading of duplicate work with its age on
  the line. The full reading is half a minute of git, so only `flow_numbers.py` takes it. `duplicate_reading`'s `kept_only`
  branch calls the same function, so `--brief` and the health line cannot disagree.

A figure its owner cannot measure prints its words and `flow_numbers.why_unmeasured` (`UNMEASURED (<the owner's reason>)`),
never a bare `UNMEASURED` and never a number. That function, the report's private `_why` made public, is the one wording of
an unmeasured figure: `--brief` (the session probe's `flow :` line) printed a bare `UNMEASURED` for each figure it could not
measure and now prints it too, with a reason that spans lines (git's stderr) joined onto the one line. A kept reading that cannot be read is now that reason, naming the file, where it raised out of `--brief`.

**Evidence.** On the live coordination directory, read only, from this branch: `10.8 trains with no outcome per 100 built`
(9 of 83 built in the 7 days, the figure `flow_numbers.py --brief` rounds to 11), and `notes on two branches UNMEASURED (no
full reading yet: run `python scripts/orchestrator/flow_numbers.py`)`, because the directory holds no duplicate-work reading.
The two calls cost 0.004 to 0.037 s and under 1 ms, plus 0.10 to 0.19 s once per process for importing `flow_numbers`. The new cases print
`33.3 trains with no outcome per 100 built · 1 notes on two branches (3 h old)` from journals and a reading kept through
`duplicate_reading`; run over the old `lane_health.py`, 4 cases and 8 expectations fail, each showing the bare `UNMEASURED`.
The retired record that case 040 plants now carries the `at` stamp its writer put on every line, as the line reads it through
`train_figures`.

**Two things found, left to the owner of the design.** Nothing takes the full duplicate-work reading on a schedule, so the
figure reads its reason until a person runs `flow_numbers.py`. And neither figure has a threshold: section 10's table said
"past its threshold there", and `flow_numbers.py` and `model_rules.json` define none; the row now says so.
