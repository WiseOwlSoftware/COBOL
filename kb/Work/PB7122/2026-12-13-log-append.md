# PB7122 — built: every handle to a log a process shares with its children appends (`detached.open_shared_log`)

**What landed.** `detached.open_shared_log(path)` is the one opener of a log a process shares with its children. On
Windows it is `open(path, "ab", opener=_append_only)`, whose opener makes a `CreateFileW` handle with FILE_APPEND_DATA as
its only write access (granted access measured 0x100084: SYNCHRONIZE, FILE_READ_ATTRIBUTES, FILE_APPEND_DATA) and wraps
it with `msvcrt.open_osfhandle`, so the system places every write through any handle to the log, inherited or not, at
its end. On POSIX it is `open(path, "ab")`: `O_APPEND` on the open file itself, which every inherited descriptor shares.
The launcher opens the log its target inherits through it, and each runner opens the log it hands its child through it,
so no plain `ab` open of a log another process writes is left. The rule is written in DESIGN-orchestrator-loop.md
section 4.9, after the landing lane's decision table.

**Sites:** `scripts/detached.py` (`open_shared_log`, `_append_only`, `_launch`), `scripts/orchestrator/land_lane.py`
(`run_attempt`), `scripts/orchestrator/review_lane.py` (`run_agent`), `scripts/orchestrator/run_probe.py` (`main`:
`stderr.txt`, which takes the tool's own timeout line after the tree's output).

**Witness tests**, each failing on the base:
- `scripts/detached.py --self-test` case 6a, the probe: a detached runner hands its log to a child that writes two
  310-character lines, then prints its own line. On the base the log reads `['RUNNER: the child ended', '1111…'` (the
  rest of the child's first line)`, 'CHILD TWO …']`; now the child's two lines whole and in order, then the runner's.
- Case 6b: the runner prints between its child's two lines. It fails on the base, and still fails with `_launch` alone
  fixed and the runner's own open a plain `ab` (`['CHILD ONE …', 'CHILD TWO …']`: the child's second line erased the
  runner's), so the runners' opens must append too; now ONE, the runner's line, TWO.
- Case 7: the opener creates a log, keeps and appends to what it holds, and raises FileNotFoundError naming a path whose
  directory does not exist, as `open` does.
- `scripts/selftests/orchestrator/land_lane/test_detached_runner.py` case_004 replays attempt 001666 through `tick`'s
  real detached launch, a planted child in place of `enqueue.py land` (its gate-record line, its NO ENTRY verdict line,
  exit 6). On the base the log reads `['land lane: attempt 000001-…-w9d ended exit 6: NO ENTRY — …', 'st (the landing
  gates nothing)', '=== ENQUEUE: NO ENTRY — … (w9d) ===']`, the incident's shape; now enqueue's two lines whole, then
  the runner's.
- The review lane's runner has no self-test of its detached shape (its self-test runs `run_agent` in its own process),
  so a scratch probe ran `review_lane.py run` through `spawn_detached` over a planted record whose agent prints two long
  lines: on the base's scripts the runner's end line lands at offset 0 over the agent's first line; now the agent's
  lines whole, then the runner's.
- The two self-test files above and seven more over the changed code are GREEN: `test_tick.py`,
  `review_lane.py --self-test`, `test_run_probe.py`, the gate's `test_await.py` and `test_driver.py`,
  `test_landing_driver.py`, `test_train_lane.py`. `detached.py --self-test` passes on Linux too (WSL2, Python 3.14).

**Left.** The logs already written (attempts 001657, 001658 and 001666) keep their lost heads. A sibling with another
trigger is PB7126: two appenders through the C runtime's own append (a seek, then a write) overwrite each other, the
telemetry sink's threads among them. Nothing of this note's own work is left.

**Acceptance.** The replay's figure: the attempt's log begins with enqueue's first line, whole, and the runner's line
follows enqueue's verdict line. Live, once main carries this: a landing attempt's log begins with `enqueue.py land`'s
first line, never with a `land lane: attempt … ended` line.
