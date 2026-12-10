# The fix lane as a rolling wave (workstream SKILL.md section 2, full text)

Read this once when you plan a chain, a successor, a campaign, a review round or a spec render. The text is the former
section 2 of `SKILL.md`, moved here unchanged (kb/Work PB3780): the scripts it describes (`wf_rolling_wave.js`,
`review_findings.py`, `prune_worktrees.py`, `plan_wave.py`, `make_dispatch_specs.py`) enforce it, and a loop unit that
runs a planned wave decides none of it by hand.

⭐ **THE FIX LANE IS A ROLLING WAVE — owner 2026-09-27 ("fix related work together … minimize repetitive context
gathering"; "use this new rolling functionality as it reduces context and token use").** Every fix-lane dispatch is
`Workflow({scriptPath: ".claude/skills/workstream/templates/wf_rolling_wave.js", args})`. There is no wave barrier:
- **Rolling pool.** `concurrency` workers pull groups from one queue, so a freed slot is refilled the moment an
  implementer returns, never after the slowest of the wave.
- **The hand-off to the landing driver; review on the branch** (MANDATORY-PRACTICES I10, kb/Work PB3027, PB3381,
  PB6580). The wave reviews nothing. THE MOMENT an implementer returns READY, DONE or DISCHARGED, ONE mechanical
  `cobol-locator` runs `landing_driver.py wake`, and the loop's landing driver (DESIGN-orchestrator-loop.md 4.9.2)
  starts its next cycle within 5 s: a READY branch goes to the train lane, a DONE one to the review lane, whose ONE
  read-only `cobol-reviewer` (the `review` skill's branch form) reviews it, a same-file predecessor's too; FINDINGS go
  to the lane's ONE review finisher per head and the branch is reviewed again (`review_lane.REVIEW_FIX_ROUNDS`, 2).
  The wave returns `staged` (READY) and `handed` (DONE). Round 1 reviews the whole branch; round 2 and later review ONLY the finisher's diff from the head the last round
  reviewed, plus the report's answers. Every finding carries a severity, and `review_findings.py verdict --blocking`
  decides: critical, high and medium block while a finisher can still answer them, critical and high only at the
  round after the last finisher; low never blocks; every non-blocking finding is a LEAD (in the report's `## Review
  findings`), filed by the enqueue unit's clerk. Owner 2026-10-18: "We should not be holding
  finished work this long, continually postponing it. Something in our process is flawed." (wave 1118: PB3331's three
  whole-branch rounds found 5, 2 and 1 findings over 2.3 h and the cap turned one LOW finding into a DECISION row).
  Only a branch stamped `Review: CLEAN` at its head is ready; the landing never reviews. `review_findings.py summary
  <scratch>` measures it.
- **No lander, no reviewer (kb/Work PB3023, PB6580).** The wave ends when its groups return; every branch reviewed CLEAN is the
  loop's landing lane's (`land_lane.py`, kb/Work PB3103), which lands each with `scripts/orchestrator/enqueue.py land`
  (the local gate's record read, never re-gated; main merged in, the DEVLOG stamp, the landing checks, one pull request
  into the merge queue); the review lane handles the reviews and their finishers, the `enqueue` unit the other
  finishers, the re-arms and the leads.
- **One step per file (kb/Work PB4396, owner 2026-11-01: "One step per file").** The notes whose claims meet on any file
  are ONE group, sized by the turns an implementer holds (`clusters.notes_cap`, the cluster size `plan_wave.py` hands
  `fix_clusters.py`: `model_rules.json` `wave.turns_per_group` + `wave.turns_per_note` per note, under
  `wave.turn_budget_fraction` of the implementer's turn cap), never by a note count; a note on a file a finished
  in-flight branch holds is planned ONTO that branch (its pred merges it first; groups.json `continues`). Past what one
  implementer holds (kb/Work PB4452, within one wave; against RUNNING work any shared FILE holds, kb/Work PB6357 item 2):
  work sharing only FILES runs beside the group as a group of its own; work on a MEMBER the group edits is the group's OVERFLOW (groups.json `overflow`), which the next
  wave plans onto the branch
  the group leaves. The chain lands ONCE, with its last link: the dispatch ledger keeps both records and the branch
  survey reads a link reviewed CLEAN that a later link carries, or will carry, IN FLIGHT (`prune_worktrees.py`
  `chain_links`). Two groups of one wave never edit one member (`check_practices.py`, `inflight.hold`, no `after:` exception); sharing a file they may (kb/Work PB4452). This replaced the
  4-note cap (kb/Work PB3704), the same-file successor (kb/Work PB3670) and, for same-file chains, kb/Work PB3381's
  "land the clean links as they come": together they built, gated, reviewed and landed one file's work once per link.
- **Dependency successors.** A campaign group blocked by another group (on the same files or not) declares
  `after: '<predecessor letter>'`. A wave dispatches only the first `wave.links_per_chain` links of each chain (the
  owner's ONE, kb/Work PB3638: "no wave may take hours"), placed in tier order so the highest tier heads the chain;
  the rest wait for the next wave. Where a wave does run a successor, it waits until its
  predecessor has returned (the landing driver reviews the predecessor on its own path, kb/Work PB6580), merges the
  predecessor's branch, and orients from that report's "For the next implementer" section and STATUS.md instead of re-surveying the file.
  A dependency link is another file's step, so NOTHING IS HELD for it (kb/Work PB3381, owner 2026-10-18: "Make the
  changes now and land the clean links as they come."): a predecessor the review lane stamps CLEAN is ready at once and the
  landing lane lands it, the successor's pull request merging on top. The train-era hold (the predecessor "lands
  THROUGH the successor") saved nothing once every branch became its own pull request (kb/Work PB3023, PB3024) and
  only postponed: wave 1118's six-link chain had six groups DONE and none landed in seven hours. Whether a branch carries a predecessor's UNANSWERED findings is read from ONE source,
  the predecessor's FINDINGS FILE (its last verdict: FINDINGS with blocking findings at a head the branch contains),
  through ONE reader, `review_findings.py last_verdict` (CLI `last-verdict`), which `prune_worktrees.py`
  `carrying_findings` and `lane_findings_file` both call; never from a report stamp, because a review finisher rewrites the
  group's one report for its own branch with no Review line whatever it returns (branch review R3-1). While that
  verdict stands, the survey holds the successor (IN FLIGHT, `waits_on`) until the predecessor's own finisher has
  answered them and landed it. A predecessor CAPPED at the round after its last finisher keeps them for that
  next-wave finisher, and its successor neither answers them nor records them again; a predecessor whose review
  finisher was sent to answer them and came back without doing so (SPLIT, BLOCKED, STALLED, killed, with or without a
  commit) is UNANSWERED: its report no longer shows them, so the successor's review covers the predecessor's content
  and records again each finding that still holds, and those findings are the SUCCESSOR's alone: the survey holds it
  only until its own review is CLEAN over a head containing the predecessor's (`prune_worktrees.review_answers`),
  one owner per case (kb/Work PB3404). The survey finds findings files by NAME only (`review-*.jsonl` in
  the coordination scratch and one level under it, and every file a stamp names) and never opens one to decide
  whether it is one. Every content problem is a TEAR, the reader's to classify: a file it cannot open or read (a
  directory in its place, a read denied), a byte-order mark, bytes that are not UTF-8, no final newline, no record, or
  a line that is not a record under the one record schema the writers share (`review_findings.SCHEMA`). A TORN file
  holds every branch it names, whatever its records say (one with no readable name, through its wave name or the stamp
  that names it): the reader reads no verdict from it (verdict TORN, with its reason, file and line), the CLI
  `last-verdict` and the survey read that same answer, the CLI exits 0, the survey holds each branch it names and each
  branch containing a head it names and names the tear in the held row, the wave reads it UNANSWERED, never capped, the
  reader never raises, and every writer refuses it BEFORE writing until the operator mends it by hand (`review_findings.py
  repair <file>`, which removes a byte-order mark, keeps a last record that only lost its newline, removes any other
  torn tail and deletes a file left with no record; a file it cannot read is made readable first) (branch review R4-1,
  R5-1, R6-1, R6-2). A successor may also follow a group in the same technological
  area (a runtime file, then its emitter).
- **A campaign is a named cluster, and it is planned, not hand-picked** (kb/Work PB2120, design section 9.1). Process
  work the fix lane cannot see (`process_only`, sites outside `src/WiseOwl.Cobol.*`: the legacy retirement `PB2108`, the
  architecture review `PB1754`) runs from its notes' `cluster:`, `blocked_by:` and the owner's `tier:` (`tier:
  ["<lead>:1"]` ranks a ready note first in that campaign, kb/Work PB3423):
  `python scripts/spec/work.py next --cluster <lead>` lists it in tier, then dependency order,
  `python scripts/orchestrator/plan_wave.py --cluster <lead> --budget-points P --dry-run` plans a wave of it (its
  dependent notes become successors, `after:`, of the groups holding their blockers), and
  `pwsh scripts/orchestrator/orchestrate.ps1 -Cluster <lead>` alternates its waves with fix-lane waves until every
  note naming it has landed. Never hand-write a `groups.json` for a campaign; a note that needs Fable or Mythos is
  held for the owner's per-dispatch approval and dispatched by the attended session. An owner instruction every group of
  the campaign must meet goes in the lead note's `## Standing requirements` section (a bullet each, kb/Work PB3359):
  the planner puts it in the spec, the args entry and the branch reviewer's prompt of every group whose notes name that
  cluster, in a fix-lane wave as in a campaign wave; never hand-edit it into `groups.json`. A bullet is a case only
  that campaign has: the owner's SORT and file I/O test rule lives in MANDATORY-PRACTICES I11 alone and is never copied
  into a lead (kb/Work PB3369; the plan_wave cases, `scripts/selftests/orchestrator/plan_wave/`, refuse the copy).
- **Why.** Orientation was ~46 % of every implementer's tokens (waves 45–57): a successor pays the file's context
  once, not once per cluster. It is a FRESH agent, not a longer transcript, because of the quadratic cost law (`references/cost-law-and-budget.md`):
  the cap exists because the sixth defect in one transcript costs more than a new agent, and the successor keeps the
  cheap part (the learned context) without the expensive part (the long transcript).
- **Args:** `{ scratch, wave, stop_file, global_stop, concurrency (plan_wave.py wave_concurrency: the gate pool's cap in force, at least 1; kb/Work PB5303),
  groups: [{ letter, lead, notes, codes, model?, after? }], gate_fix_rounds (1), gate_await_wait_s (540) }`. A group's `model` is the planner's
  routing (P1, kb/Work PB3868); a group without one runs the `model` of `.claude/agents/cobol-implementer.md`, so one wave can mix Sonnet and Opus groups.
- **Return payloads are capped** (kb/Work PB1912, owner 2026-10-02): an implementer's `summary` is at most 900 characters,
  `leads` at most 6 of at most 500, and a finisher's final text at most 25 lines, because everything an agent returns is
  re-read by the orchestrator on every later turn. The detail lives in the report file. Experiment pending: compare the
  workflow output size with waves 1001 (31,864 bytes) and 1002 (27,210).
- **Specs.** Render them with `make_dispatch_specs.py <groups.json>`, which takes the same groups plus `slug`,
  `group`, `root`, `files`, `body`, an optional `pred` text (predecessor or resume instructions) and the optional
  `after` (ignored by the renderer; the workflow uses it), and `file_set`, the list of files the group changes
  (`plan_wave.py` writes it; without it the renderer computes the set from the group's notes). Spec files are keyed
  on the full letter: `msg-w<wave>-<letter lower-cased>.txt`. Once its `check_practices.py` run is GREEN the renderer
  also RECORDS every group in the dispatch ledger (`dispatch_ledger.record_dispatch`, an upsert on wave and letter that keeps a re-rendered group's first `at`, kb/Work PB3392; `--coord
  DIR`), the ledger's one writer, so the planners' file-set partition and the landing check see a hand-planned wave too
  (kb/Work PB3186); a RED render records nothing (kb/Work PB3114). It refuses, before writing, a `scratch` or
  `stop_file` that is not an absolute path (and a scratch inside the checkout): quote Windows paths in Git Bash.
  `check_practices.py <groups.json>` refuses two groups that edit the same MEMBER (`inflight.hold`: a member of one
  matches a member of the other on a file both claim), `after:` or not; two groups that share only a file, or claim it
  whole, run side by side and git's merge combines them (multiple editors per file, kb/Work PB4452, owner
  2026-11-02). The partition reads members the same way (DESIGN-orchestrator-loop.md section 9 item 1b):
  give a note's `**Sites:**` paragraph its members (`path#Member`, or `` `path` (`member`, ...) ``, a `:line` after
  the path optional: MANDATORY-PRACTICES R3, `work.SITES_RULE`), or `(whole: why)` when the change takes the file throughout (`work.py check` refuses a code file named with neither, and a name the
  file does not declare, for a held note: kb/Work PB3797), or the planner claims the whole file (one step with the wave's other groups on it, and a whole claim neither holds nor is held by RUNNING work: `inflight.hold` needs a member on both sides, kb/Work PB4452); a note with no site block holds nothing and is planned UNPARTITIONED, never held.

## Trains (kb/Work PB6357, owner 2026-11-28)

An implementer runs NO whole-population gate: its targeted tests and the cheap audits, then `python scripts/gate.py --audits-only` (the gate's own
audit set, kb/Work PB6401) GREEN at its head, then `READY`. THE LOOP RUNS THE TRAIN (kb/Work PB6398,
`scripts/orchestrator/train_lane.py`, stepped by every landing-lane tick; design section 17.6): it plans a train when `train.train_due` says so (kb/Work PB6981,
the one rule): N READY branches, or two or more, or ONE that has waited `train.lone_wait_min` (40 min), or
`train.docs_lone_wait_min` (120 min) when its diff is only kb/, DEVLOG/ and docs/; a free gate slot builds no train, and a
docs-only branch rides any train the others build; builds it (`train.py build`: the first N READY branches, whatever files they share (kb/Work PB6517),
N from `measured_params.train_n`, merged into `train-<id>` in its own worktree, a member whose merge conflicts turned SPLIT under
`## Train merge CONFLICT` so a finisher resolves it; then the gate's audits
on the merged train, each member whose changed path a red audit names turned SPLIT (`mark_red`) and the train rebuilt without it, a red no member
explains left to the gate, design section 17.7; the report `.pending`);
gates it ONCE (`pwsh scripts/build-local.ps1 -Priority BelowNormal`, a detached `landing`-class gate in a gate slot); on GREEN releases it (the DONE
report the review lane reviews once, its HEAD the gated tip with the commits made on the train after its build listed; the landing lane lands it
with ONE DEVLOG entry) and records it; on RED shelves it (`.red`) and bisects by halves,
releasing each GREEN subset, until the red member, whose report turns SPLIT (its finisher), and records it red. No operator step:
`python scripts/orchestrator/train_lane.py status` shows the train in flight, and `train.py plan|build|release|bisect|record` remain the same
functions by hand (a hand-built train is carried like the lane's). `enqueue.py land` refuses a branch that is no train
while READY branches no live train carries wait (`--solo "<the owner's words>"` exempts one). Each returned group's tokens are recorded with
`landing_measure.py group <slug> --notes N --files F --transcript <agent transcript> --cap C`, and the group cap follows the measured tokens per fix.
Groups: notes sharing a site file are one group (a union over the cap splits by member); related file-unions of one area are packed up to
`wave.pack_notes_cap` (`clusters.pack_by_cost`); `make_dispatch_specs.py` refuses a group whose notes or files a RUNNING ledger entry holds.
