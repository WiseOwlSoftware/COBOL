## Entry 4812 — 2026-12-15 23:31 PST — The old system's machinery is deleted; a change lands through a pull request and the merge queue

Owner instruction, 2026-12-15: finish the switch to the new system, and make the proper change, not the smallest. Decision note: PB7242.

**Deleted** (git grep found no caller outside the deleted set; each script's self-tests and docs went with it):
- The orchestrator loop and all of its lanes. This covers `orchestrate.ps1`, its units, `LoopLock.psm1`, steer and stop, and autostart with its installers. It also covers the landing driver, `land_lane`, `train`/`train_lane`/`train_state`, `review_lane`/`review_findings`, `jobs`, `plan_wave`, `next_unit`, `groups`/`clusters`/`inflight`/`reports`/`ready`/`checkpoint`, `dispatch_ledger`, `owner`, `ledger_state`, `lane_health`/`lane_measure`/`lane_replay`, `landing_check`/`landing_measure`/`landing_states`, `flow_numbers`/`id_ratchet`, `progress`, `enqueue` and `adopt_main`.
- `scripts/probe.py`, `prune_worktrees.py`, `git_merge.py` and `verdict_line.py`.
- The hooks `dispatch_guard`, `golden_registered` and `unpushed`.
- The workstream and kb-sync skills (with `make_dispatch_specs` and `check_practices`), `MANDATORY-PRACTICES.md`, `CONSTRAINTS.md` and `DESIGN-orchestrator-loop.md`'s lane sections.

**Cut:**
- The guard hook's rule 2b. It refused a loop unit's push to another repository. Rule 2 now names the pull-request route.
- `session_probe.py`: its stops, branches, holds, slots, growth, flow and lanes lines.
- The session-start hook's long output. It now prints the pointer to the session-start skill and the tooling lines that need attention.
- `linux_gate_record.py`: its run and question starts, which only the landing lane called.
- `gen_ledger.py`: work in flight.
- `work.py`: its flaky-case register checks, which read the train state.
- `model_rules.json`: its wave, train and lane_health sections.
- `DESIGN-landing-pipeline.md` and `DESIGN-orchestrator-loop.md`, each down to the sections that kept scripts cite.
- The skills and agents, which now carry facts and how-to.

**Kept:** build-local and the gate, the spec tools, the conformance-suite harness, `alloc`, `mailbox`, `budget`, `account`, `run_probe`, `watch_agent`, `ruleset`, `cancel_superseded`, `host_restarts`, the toolchain scripts, and the GnuCOBOL differential and NIST tools.

**Notes:** 70 open notes about the deleted code are retired. PB6996 and PB6997 landed, because each rule now has one enforcing function.
