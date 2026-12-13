## Entry 4749 — 2026-12-13 09:08 PST — A lost host twice is RED, a first loss is gated again, a held release is told once, and a flake's close waits for its case (PB7074)

**PB7074: the rest of W2 (DESIGN-landing-pipeline.md section 3.1).** The UNOBSERVED class and the release rule had
landed on the gate branch. Four parts were still missing: the hang and death arms of UNJUDGED TWICE, the hold after an
exhausted second run, the held release, and the close refusal.

- **A host that hangs or dies twice.** A host that DIED (red, not killed by the watchdog, vstest's `The active test
  run was aborted` in its log: `gate_legs.host_died`) is `NOT RUN [host-died]`, a new ENVIRONMENT cause. Recorded, such
  a gate read `RED — Unit RED; Unit POPULATION NOT EXACT` and named its one member. `gate_reuse.PassCarry.carry` hands
  forward every hang (`hang_names`: the tests its stacks name, or `<assembly> host hung`) and every death, at every key
  the runs share, whether or not the earlier run passed anything. A host hung again in a name the first hang named, or
  dead again, on a host with no resource signature, is `RED — UNJUDGED TWICE` (`Gate._twice`, at the exclusive stage,
  the preflight and the verdict). A preflight death ends the gate as a preflight hang does (`Gate._lost`).
- **A first hang and an exhausted second run.** A HUNG gate is no verdict about the train (`train_state.READ_PHASE`):
  a hang of the train, a half or the base's control is gated again in the same worktree, and a first hang is never
  searched or bisected. The fold's special case that sent only the control's hang to UNJUDGED is gone, since every hang
  enters it; `train.locate` still refuses a control that is neither GREEN nor RED. After GATE_TRIES gates with no
  verdict the lane holds the train one HOLD_MIN (`held`) and gates the same train again. The train is kept, and its
  members ride no other train. `train.locate` lost its probe-first and confirmed modes: a red that names no check
  starts at step 4, the base's own gate.
- **The held release.** A GREEN that observed a case or host only the second time is GREEN, not RUNNING. The lane
  journals one `unobserved` event per case: the case, the runs that could not judge it and the run that passed it,
  each with its host's reading (`host_reading`), and the members. It tells the account once per held read and waits in
  GREEN until an open defect names each case in `flaky_cases` (`hold_release`, `unfiled_flakes`). `lane_health` prints
  the held release (its notice sent, `held_key`) with ⛔, its case and its evidence, and does not count it as a stall.
- **The close refusal.** `work.py check` refuses a closed `flaky_cases` defect while a train journal shows its case
  unobserved since its fix landed (`unobserved_since_fix`). "Since" is decided by the tree: the train's base must carry
  the commit that closed the note (`close_commit`). A train that carried the fix only as a member does not count, so a
  flake recurring elsewhere never blocks its own fix. A note reopened and closed again counts only trains on bases that
  carry the later close. The journal is the train journals' `unobserved` events (`train_state.unobserved_events`); no
  second file copies them. It is read through `train_state` alone, because a compiler test imports `work.py` and lane
  code there would put the whole lane in the code lane; `train_state.py` is declared a code read.
- **Replays** (`scripts/orchestrator/testdata/lane_replay/`): the preflight hang of train 20261208T121621Z twice, the
  host death of 20261129T182540Z twice, the exhausted second run of 20261205T001210Z (one hold, the same train gated
  again), and the RepoDrift death of 20261203T021901Z observed and passed the second time (held, told once, released
  on the tick its defect is filed).

