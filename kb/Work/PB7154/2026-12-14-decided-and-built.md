# PB7154: decided Yes by the owner, twice, and built

## The answers

Both answers reached the building session through the coordinating session, which put each question to the owner and
relayed his word. The building session did not hear the owner directly.

1. **The note's question** (may `enqueue.py land` refuse a branch whose change touches `scripts/**` until `bash
   scripts/linux-gate.sh --legs repo-drift` is GREEN at its head?), put as the note states it: only a change that
   touches `scripts/**`, no Linux run for compiler changes, nothing in the per-change gate. The owner, 2026-12-14:
   "Yes".
2. **A second question**, asked because of the first answer. A refusal with nobody to make the run would have stopped
   every landing of a script change for a finisher: 5 of the last 13 merged trains touch `scripts/**`. So the
   coordinating session asked whether the lanes may start the Linux check themselves, as part of a landing's own run,
   holding a gate slot. The owner, 2026-12-14: "Yes". The question as put to him said the run would hold "the same
   one-heavy-run slot so it never runs beside a Windows gate". What is built is one of the host's two gate slots, like
   any gate, so a Linux run can stand beside one Windows gate of another worktree; the coordinating session said the
   stronger wording was its own, not the owner's request, and undertook to correct it with him.

The second answer narrows a standing owner rule, "no gate starts the Linux tool". The rule is restated, not given an
exception: DESIGN-test-build-ci.md section 3.15 opens with it, and `scripts/test_linux_gate.py` holds it as ONE
STARTER.

## What is built

- **The record.** A run of `scripts/linux-gate.sh` that tested a head writes `TestResults/linux-gate/record.json`
  before its verdict line: the head, the verdict line, each leg's status, the time. `scripts/linux_gate_record.py` is
  its one writer and reader; `python scripts/linux_gate_record.py show` prints it and whether a landing reads it as
  proof.
- **The slot.** The tool holds one gate slot of the host it is started on, from before its clone to its verdict.
- **The landing's check** (`enqueue.linux_tested`, the step after the gate's record). A change that touches a path
  under `scripts/` lands only when the record reads GREEN, with `selftests`, `repo-drift` and `inert-watch` GREEN, at a
  head that covers the tip by the gate record's own coverage rule. Otherwise exit 14, `UNTESTED ON LINUX`, before
  anything is merged, and the report names the command, or the legs' logs when the run at the tip is RED.
- **The lane's run** (`land_lane.linux_first`). The runner of the landing lane's own landing asks the landing's
  question first and makes the run when it is not yet made: `linux_gate_record.run`, the tool's one start by a
  script, in the landing class of the gate slots. Then it starts the landing.
- **The replay the note names**, as arms of `enqueue.py`'s self-test: a planted branch that touches a script, with a
  GREEN gate record and no Linux record, is refused; with the record it is taken; a change that touches no script is
  taken with none. Further arms: a RED record, a run of other legs, a torn record file, the coverage rule, a branch
  that never carried the record's writer, and one that deleted it.
  `scripts/selftests/orchestrator/land_lane/test_linux_first.py` replays the runner with a planted tool.

## What building it found

- **Git for Windows' bash cannot write to the attempt's log.** The log several processes append to is opened for
  append alone (`detached.open_shared_log`), and bash reads a handle with no other write access as one it cannot
  write. Handed that handle, every line the script itself prints was lost, its verdict line among them. The runner's
  replay caught it before any landing ran: the planted tool's lines were missing from the log. Control: with the handle
  the planted `echo` exits 1 and the log is empty; through a pipe it exits 0 and the line is there. The start copies the
  tool's output through a pipe, and the record module's case hands it the lane's own kind of log.
- **The exit code proves nothing.** The tool is started inside `gate_slot.py run`, which can exit 1 or 2 itself with no
  verdict of the tool. So the runner decides by the record: it asks the landing's question again after the run.
- **A verdict line of an earlier run must not be read as this run's.** The runner reads only what the log gained
  since it started the run.

## Decisions taken while building

Each is a decision about the codebase, taken by the building session and stated here.

- **A branch cut before the tool wrote a record owes no run.** Such a branch carries the record's writer neither at
  its tip nor at its merge base, so its own tool can leave no proof. The landing says so and takes it; the branch is
  held to the rule from its first merge of main. Refusing it instead would have sent every script-touching branch in
  flight on the day of the landing to a finisher whose whole work is `git merge origin/main`. A branch whose merge
  base carries the writer is held to the record even when its tip deletes the writer.
- **A Linux host that cannot run the tool** ends the attempt exit 2 with the verdict `LINUX NOT RUN`: the lane
  retries it once at the head, a second is named in the handoff for the operator, and no finisher is sent. This is
  the lane's standing treatment of a cause in the environment. While the host is down, no script change lands; that
  is the rule holding, and the operator's line names the host's reader (`python scripts/toolchain.py linux-host`).
- **The run is not made beside a gate of its own worktree** (the landing answers GATE BUSY and the retry makes it),
  and never again at a tip whose recorded run is RED.

## What is not built

- The lane's run has no time bound of its own. A WSL that hangs holds the attempt and its slot until its process is
  ended; `gate_slot.py status` marks the slot `LONG HOLD`.
- Nothing runs on Linux for a change that touches no script, and no Linux leg of the compiler tests is in any gate:
  the note did not propose either.

## The measurement

One run of the asked legs on this host, from the Windows side, at 16bfc1e06a: 9 minutes 24 seconds from start to
verdict (08:42:57Z to 08:52:21Z). The build took 118 s, the 283 Linux script self-tests 423 s, RepoDrift 41 s (352
passed). `=== LINUX GATE: GREEN (legs selftests repo-drift inert-watch; HEAD 16bfc1e06) ===`. A bounce costs the merge
group's run (22 minutes for pull request 2778), then a gate and a landing again.
