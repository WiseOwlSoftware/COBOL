# PB7124 — the semgrep baseline, declared a pin, became a compiler test's input: the Linux watch saw the read

## What happened

The change that gave the semgrep baseline its entries by identity also declared it a pin
(`tests/WiseOwl.Cobol.Tests.RepoDrift/pins.json`: `"scripts/semgrep/baseline.json": "findings"`), so the PIN GROWTH
audit judges its growth. The pin census, `RegistryShapeDriftTests.EveryPinAndBaseline_HoldsEntriesOnly`, opens every
declared pin, and it is a compiler test. The file is in a tooling tree with no `CODE_READS` entry, so the lanes'
classification said no compiler test reads it. The local gate was GREEN; the merge group's `Linux shard 13/16` was red:

    opened: scripts/semgrep/baseline.json
    === INERT WATCH: RED — 1 watched path(s) were opened while the tests ran (0 inert, 1 in the tooling lane), so a lane that runs no compiler test would skip a test that reads them: give an inert one a READ entry and a tooling one a CODE_READS entry in scripts/lane_classification.py naming its reader, or make the reader an audit or a script's self-test (kb/Work PB2878, PB4395) ===

The watch was right. With no entry, a change to the baseline alone would have gated in the tooling lane, with no
compiler test, and RepoDrift's recorded pass would have stood for a tree whose baseline the census had never read.

## Why only Linux saw it

The watch runs around the Linux test runs. Its static twin, the INERT LANE audit (`scripts/inert_lane.py check`,
every gate, every host), reads what a compiler test names through `TestRepo` or spells in a string literal. The census
names the declaration and computes each pin's name from it, so the twin saw the declaration and none of the pins.

## The fix

- `scripts/lane_classification.py`: a `CODE_READS` entry for `scripts/semgrep/baseline.json`, naming the census.
- `scripts/source_reads.py` (`PATH_DECLARATIONS`, `_declared_readers`, `code_readers`): the twin reads the pin
  declaration and takes every path it names as a read by the census, a file or every file under a directory. A pin
  declared in the tooling lane is an INERT LANE finding on every host, in the audit phase, naming the pin and its
  reader. A declaration that does not hold its object is refused.
- `scripts/selftests/inert_lane/` (`fixtures.py`, `test_scratch_repository.py` cases 09 to 11, `test_wiring.py`): the
  replay, a planted declaration that names a file and a directory of a tooling tree (three findings; clean with a
  `CODE_READS` entry over each; a pin outside the tooling trees and an undeclared file are not read); a declaration
  without its object is refused; and on the real tree each declaration the twin reads from is a file.
- `docs/rearchitecture/DESIGN-test-build-ci.md` section 3.18, `DESIGN-landing-pipeline.md` section 5.4 and
  `DESIGN-orchestrator-loop.md` section 16.12 say so.

The other declared pins need no entry: `scripts/spec/data/cite-resolve-baseline/` lies under the `scripts/spec/`
entry, and the rest are outside the tooling trees.

## Proof

- The real tree with the new read and without the entry, on Windows: `python scripts/inert_lane.py check` printed
  "RepoDrift's RegistryShapeDriftTests (EveryPinAndBaseline_HoldsEntriesOnly opens each declared pin), through
  tests/WiseOwl.Cobol.Tests.RepoDrift/pins.json reads scripts/semgrep/baseline.json, which is in the tooling lane" and
  `=== INERT LANE CHECK: RED — 1 finding(s)`. With the entry: `=== INERT LANE CHECK: GREEN — 15067 tracked inert
  path(s) under 4 INERT entr(ies), 10 READ ===`.
- The watch itself, on Linux, in a WSL clone, around one open of the file (`python3 scripts/inert_lane.py watch -- cat
  scripts/semgrep/baseline.json`): at the head before the fix `opened: scripts/semgrep/baseline.json` and `=== INERT
  WATCH: RED — 1 watched path(s) were opened while the tests ran (0 inert, 1 in the tooling lane)`, the merge group's
  red; at the head with the entry `=== INERT WATCH: GREEN — no inert or tooling-lane path was opened (1521
  director(ies) watched; command exit 0) ===`. RepoDrift itself was not run under the watch on Linux here: the tool
  that does it cannot run on this host (`kb/Work/PB7155.md`). The merge group's watch named this one path and no other.
- `python scripts/self_tests.py --only` over the five inert-lane self-tests: `=== SELF-TESTS: GREEN — 5 ran in 21s`;
  `test_scratch_repository.py`: `PASS (12 cases, 13 expectations)`. With the new read taken out of `code_readers`,
  the same file is `FAIL (12 cases, 13 expectations, 3 failed)`, the three new cases.
