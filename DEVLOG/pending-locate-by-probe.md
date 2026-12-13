## A red train is located by probes against a control at its base; MAIN RED stops the line

kb/Work PB7077, built from docs/rearchitecture/DESIGN-landing-pipeline.md section 4 on the train journal of PB7066.

**The mechanism replaced.** The old lane bisected a red train by gating halves through the whole population. It counted
any red subset as a reproduction and never looked at the base. Over the measured two weeks this cost 65 subset gates and
25.4 gate-hours. It also named 64 members with no control at the base, and the same main red was blamed on members of 5
unrelated trains.

**The search.** `train.locate` is pure, and the lane runs what it asks:
1. Probe the red gate's failed checks at the base. A check that fails there is MAIN RED.
2. Probe the rest with each member alone, a train of one included.
3. Probe prefixes of the merge by halves, and name the last member of the shortest failing prefix, "beside" the members
   before it.
4. Only when no probe reproduces the red does the base get a whole-population gate (`<id>-c`, cached per base). RED there
   is MAIN RED, recorded with only the probe-spelled checks that gate failed, never its reasons. HUNG there is a
   sample: the control is gated again (UNJUDGED) and never cached. A MAIN RED record with no check clears when main
   moves, since nothing can probe it. GREEN there names the member of a train of one, or sends a longer train to halves. A half that is red only
   on other checks is not a reproduction (PB6643, closed).
5. Halves that all pass are a flake. A later train that fails only flaked checks is not searched until an open kb/Work
   defect names them.

A HUNG gate starts at step 4, since a hang is a sample.

**The probe.** `scripts/probe.py` checks out the base in a reused per-account worktree and merges the tips. It builds with
the gate's build and runs exactly the named checks through the gate's host and retry channel, in a `landing` slot. It
answers PASS, FAIL, UNOBSERVED or NOT RUN for each check. The lane starts it detached and reads its answer file.
`train_lane.gate_checks` now writes the red gate's checks: each failed case in the run's trx files and each red audit.

**The lane.** The lane gains:
- the PROBING phase;
- the `probe-launched`, `probe`, `control` and `flake` events;
- `main-red.json`, which plans no train until a probe at a newer `origin/main` passes. `lane_health` prints it as ⛔;
- the remainder train, which the parent's `finished` names and `ensure_remainder` plans at once, or after a crash;
- a named member that is no longer READY is not marked;
- train ids that never reuse a journal.

`lane_measure` counts the attribution gates (`-b` and `-c`), the probes, and the members named with no control.

**Replay.** Three new incidents come from recorded trains:
- 20261129T031339Z. A main pin red was blamed on a member. It is now MAIN RED in one probe.
- 20261212T074209Z. A census pin was red on main. It is now MAIN RED in one probe, with no subset gate.
- 20261129T044350Z. A member was found by three subset gates. Nine probes now name it, and its seven peers ride the
  remainder.

The sweep covers every new phase and effect: 1326 runs, 0 failures.

**Acceptance.** Before: `lane_measure.py --account mythos --until 20261212T190413Z` printed 65 subset gates, 25.4 h, and
64 named with no control. After: `lane_replay.py recorded` over the 73 measured red trains printed 44 attribution gates,
42.8 h, 178 probes, 0 named with no control, and 20 MAIN RED. By mechanism:
- main reds (C): 21 gates before, 0 after;
- members' own reds (A): 26 before, 0 after;
- non-observations (D): 18 before, 44 after. Each pays the base control until PB7074 makes them UNJUDGED. PB6773 stays
  open on that root.

**Self-review.** One mechanism finds the red: `train.locate`. `bisect_next` is now only step 4's halves. Each step calls
exactly its row of PHASE_EFFECTS, which the drift case holds. No effect is called on a hot path. One fact had two
writers: the train id, which two plans in one second could reuse. `new_train_id` fixes it.

**Tests.** The self-tests for train_lane, lane_replay, lane_measure and lane_health are GREEN.

**Finish (wave 20262486 B).** The branch was dropped from a train for a merge conflict with main. Merging `origin/main`
(stream A, PB7066 and its review fixes) conflicted in `lane_health.py` (the docstring and `WAITS`: both sides kept,
PROBING beside the planner's `LANE_FAULTS`), `lane_replay.py` (the World's docstring, its `_select`, which now honours
main's `waits` at `self.head()`, and `world()`'s arguments) and `train_lane.py` (the plan row's effects: main's
`carried` beside `main_head`, `probe`, `probe_answer`; both `new_train_id` and main's `still_waiting` kept). The replay
of the 73 recorded red trains reads the merged journal as before: `65 (25.4 h) before, 44 (42.8 h) after; 178 probes;
0 named with no control probe; 20 MAIN RED`.

Then step 0 of the search (kb/Work PB7077 addendum `2026-12-12-step0-paths.md`): two generator refusals on 12-13 cost 5
bisection gates although the first train's gate itemized both paths. The gate read journals the verdict's itemized
lines as `findings`, and `train.locate` names each member a finding names a changed path of, with no probe and no gate.
`train.path_offenders` now matches a CI log's absolute spelling and a tool's spelling relative to the path's top-level
directory. Two incidents replay tonight's trains: 0 probes, 0 attribution gates, both members marked; with step 0
disabled the first takes 5 probes.
