# DESIGN — The unattended orchestrator loop

Scope: a PowerShell supervisor that runs the fix lane as a sequence of short, FRESH headless `claude -p` sessions,
each doing ONE bounded unit of judgment, and the deterministic scripts that do everything else.

## 1. Why this shape

Measured: the orchestrator main thread averaged about 350k tokens of context per model call and was
about 8 % of spend; the agents it dispatched were the other 92 %. The cost of an orchestrator turn grows with its
context, and compaction keeps the context large. A fresh session per unit starts small every time, and its handoff
file is the only state it inherits. Everything that needs no judgment (allocating ids, choosing the next wave,
estimating the quota, checking the inventory did not regress, deciding which unit runs next) is a script, because
local CPU time is free and tokens are not. The LLM is used for judgment only: reading agent reports, resolving a
dropped cluster or a merge conflict, adjudication, and recognising a decision only the owner can make.

The metric is the one the project already has: GAP rows in `tests/version-matrix/inventory/` (one JSON file per row)
closed per weekly-quota point.

## 2. Components

| Path | Role |
|---|---|
| `scripts/orchestrator/orchestrate.ps1` | the supervisor loop (section 4); PowerShell 7 |
| `scripts/orchestrator/next_unit.py` | the deterministic choice of the next unit (section 3.2) |
| `scripts/orchestrator/land_lane.py` | the LANDING LANE: the supervisor ticks it for as long as it lives, beside every unit and between them, and it starts `enqueue.py land` for every branch WAITING TO LAND the moment it is ready (section 4.9) |
| `scripts/orchestrator/steer.ps1` | the OPERATOR's one way to name the loop's next unit: a validated `handoff.operator.json` (section 4.8) |
| `scripts/orchestrator/units/*.md` | `common.md` (the rules every unit obeys) plus one short prompt per unit type; they reference files, never paste them |
| `scripts/orchestrator/handoff.schema.json` | the contract between a unit and the supervisor (section 5) |
| `scripts/orchestrator/alloc.py` | the one locked allocator for DEVLOG numbers, `PB` ids, `COBOL####` diagnostic codes and wave numbers (section 6) |
| `scripts/orchestrator/inventory_ratchet.py` | the closed-rows ratchet (section 7) |
| `scripts/orchestrator/budget.py` | the weekly and session quota estimator (section 8) |
| `scripts/orchestrator/plan_wave.py` + `model_rules.json` | the deterministic wave planner's plan (five stages over one `PlanState`) and its command line, and its routing and cost constants (section 9) |
| `scripts/orchestrator/reports.py` | THE fleet-report reader: a report's name, status line, header fields, review stamp and the one finished predicate, the one order of reports, the notes a report answers, and the branch survey's index of them (sections 9, 16.3) |
| `scripts/orchestrator/inflight.py` | what is in flight and whether a claim meets it: the in-flight file sets and units, their classification, the local branches as the planner reads them, and the ONE rule of meeting (`Claim`, `hold`: a shared member; sections 9, 16.3) |
| `scripts/orchestrator/clusters.py` | the plannable population: the notes, the fix lane's and a campaign's clusters, their tiers and claims (sections 9, 9.1, 16.3) |
| `scripts/orchestrator/groups.py` | a group of a wave: its shape, model, cost, predecessor instruction, standing requirements and rendering as a groups-file entry (sections 9, 16.3) |
| `scripts/orchestrator/once_rule.py` | THE once rule: a dispatch spec states each sentence once (the sentence, the test `check_practices.py` applies, the repair `groups.join_preds` applies) |
| `scripts/orchestrator/dispatch_ledger.py` | the dispatch ledger's one writer, its hold and its release, and the partition's measurement (sections 9, 16.3) |
| `scripts/script_layering.py` | the pipeline scripts' import DAG, declared once and held by its own `--self-test` over the tree (section 16.10) |
| `scripts/orchestrator/coord.py` | names the coordination directory, loads `model_rules.json`, reads and writes JSON atomically through `scripts/sharedfile.py` (the one Windows share-retry rule, which `capacity.py` uses too), and holds its one short mutex (`locked(cdir, name)`: the allocator's and the landing lane's records') |
| `scripts/orchestrator/mailbox.py` | the two attended sessions' mailbox: send, list, take, finish and watch messages, and `operator-session.json` (section 15) |
| `scripts/account-profile.ps1` | seeds a named account's config dir from the default one (section 2.1) |
| `scripts/orchestrator/account.py` | the ONE resolver of the Claude account a script runs as: its config dir, its global config and account id, its row of `model_rules.json` `accounts` (section 2.1) |
| `scripts/orchestrator/watch_agent.py`, `watch-agent.ps1`, `open-watchers.ps1` | the token-free view of running agents in Windows Terminal tabs (section 13) |
| `scripts/orchestrator/test_*.py`, `test_orchestrate_*.ps1`, `testdata/` | the self-tests and their fakes (section 12) |

The coordination directory lives OUTSIDE every git worktree so that no worktree, branch switch or `git clean` can
lose it, and every session and agent sees the same copy. Default `E:\COBOL-coord`; override with the environment
variable `COBOL_COORD_DIR` (every Python tool) or `-CoordDir` (the supervisor, which exports `COBOL_COORD_DIR` to
the tools it runs). Contents:

| File | Writer | Meaning |
|---|---|---|
| `alloc.json` | `alloc.py` | the highest value reserved so far per kind |
| `alloc.lock` | `alloc.py` (through `coord.locked`) | the allocator's lock (atomic create; stale after 60 s) |
| `readings.json` | `budget.py --record` (the owner, by hand) | owner-meter readings, a list of `{noted_at, account, weekly_pct, session_pct, session_reset}`; each account reads only its own (section 8) |
| `orchestrate.lock` | the supervisor | one instance only: `{pid, started_at, host, lane}`, `lane` the supervisor's account lane (`owner.py --lane`), recorded as it takes the loop; as it ends the supervisor moves it to `orchestrate.last.json`, so the loop's STOP and fleet stop keep addressing the lane that last ran the loop (`coord.loop_lane`) |
| `STOP` | the owner (`stop.ps1`) | closes work down as soon as possible without losing any: a running unit is wound down (below), then the loop ends; `stop.ps1 -Clear` removes it |
| `checkpoint.json` | the supervisor (`checkpoint.py`) | the running unit's frequent handoff (section 5.1); moved to `logs\` when the unit ends, so a survivor means the supervisor died |
| `milestones.jsonl` | the running unit's model | one line per milestone; moved to `logs\` when the unit ends |
| `STOP-UNIT` | the supervisor | asks the running unit to start no new step, launch no fleet (`dispatch_guard.py` refuses one in a loop unit) and hand off once its current step ends (section 4.3); created for either context cap and for `STOP`. A signal to the UNIT only: the landing lane does not read it, so the soft cap holds no landing |
| `scratch\STOP-loop` | the supervisor | the LOOP's fleet stop (section 4.6), created with `STOP-UNIT` for `STOP` and for the HARD context cap only, never for the soft cap (section 4.3): every implementer and lander the loop dispatched checkpoints, commits and returns `SPLIT`. It records its writer (`{writer, pid, started_at, why}`) and ends with that supervisor: removed as the supervisor ends and at the start of the next unit, and by any reader that finds its writer ended (`coord.loop_fleet_stop`). The landing lane starts no attempt while it exists (section 4.9) |
| `scratch\STOP` | the owner (`stop.ps1 -Global`) | the GLOBAL stop (section 4.6): every agent of every session obeys it, and the loop ends; nothing but the owner's `stop.ps1 -Clear -Global` removes it |
| `handoff.json` | the running unit | its handoff (section 5); the supervisor archives it beside the unit's log (`logs\<time>-<unit>.handoff.json`, or `.handoff.invalid.json`) and REMOVES it when the unit ends. One present when a unit STARTS was written by no unit of this run (a hand edit): the supervisor archives it as `logs\<time>-<unit>.handoff.orphan.json` and says so; it steers nothing (section 4.8) |
| `handoff.last.json` | the supervisor | the newest VALID handoff of the WORK chain, which the next unit reads and `next_unit.py` decides from: a unit's own, one the supervisor synthesized for a dead unit (section 5.1), or the operator's steer once its unit starts (section 4.8). |
| `handoff.operator.json` | the operator (`steer.ps1`) | the operator's pending steer (section 4.8): validated against `handoff.schema.json`, it wins the next choice over every other handoff and is consumed (archived beside the unit's log, copied to `handoff.last.json`) when its unit starts |
| `scratch\dryrun-<pid>\` | the supervisor under `-DryRun -Unit` | that dry run's own steer (`handoff.operator.json`, section 4.8), never in the machine-wide TEMP; removed when the run ends, and one a killed run left is reaped by the next supervisor start |
| `scratch\` | the units and their fleets | the fleet scratch directory (`{SCRATCH}`): specs, `groups.json`, the Workflow args, and `reports\`, which `plan_wave.py` reads for finishers; it persists across units |
| `land-lane\` | `land_lane.py` (the landing driver's `land` step, its detached runners, the enqueue unit's `collect` and `rearm`, the operator's `clear-halt`) | the landing lane's state (section 4.9): `attempts\<id>.json` (one per `enqueue.py land` run: branch, head, log, runner pid, exit code, verdict, end head, collected), `survey-<lane>.json` (the last tick's branch survey for the account lane that ticked: each account reads only its own, because a row's state is judged for the account that surveyed; `next_unit.py` reads it), `rearm\<branch>.json` (the enqueue unit's re-arm of a branch at its tip: one more attempt at an unchanged head), `unclosed-prs.json` (each pull request of a train that is over that the last tick to act could not close, with GitHub's answer; `lane_health.py` prints it with ⛔: DESIGN-landing-pipeline.md section 7.4), `HALT` (a run ended QUEUE NOT ACTIVE) and `tick.lock` |
| `clusters-open.json`, `clusters-half.json` | `plan_wave.py` (not `--dry-run`) | the latest `fix_clusters.py --json` views it planned from |
| `clusters-campaign-<lead>.json` | `plan_wave.py --cluster` (not `--dry-run`) | the latest campaign view it planned from: the open and half clusters, `deps` and `waiting` (section 9.1) |
| `inflight-groups.json` | `make_dispatch_specs.py`, for every group it renders once its `check_practices.py` run is GREEN (a RED render records nothing; the planner's waves, which it runs, and a hand-planned wave alike), through `dispatch_ledger.record_dispatch`, an upsert keyed on (wave, letter); `plan_wave.py --release` | the dispatch ledger: every rendered group whose notes are not all landed or retired, with its slug, notes, exact file set, the lane that dispatched it (`lane`) and when it was first recorded (`at`, kept by a re-render); every plan's file-set partition reads it (section 9 item 1b), so a dispatched group is in flight before its agent has a worktree or a commit, and the landing check (`landing_check.py`, run by `enqueue.py land`) reads it for a landing's declared set, its dispatch order and an in-flight branch's identity (the ONE group its report names, else the one that best covers its diff); a wave entry never expires and an aborted one is released with `plan_wave.py --release <wave|group|note>`. It is never written from a scrape of a prompt; an entry with `hand: true` or a non-numeric wave is ignored by every reader and dropped by the next record (`coord.ledger_groups`; section 9.1) |
| `member-index/<treeKey>.members.json.gz` | `plan_wave.py --cluster` (`member_index.current`), not `--dry-run` | the member index regenerated for the planner's own tree when no committed record has its `treeKey`: the planner never plans on a stale index. A `--dry-run` only reads this cache and regenerates into its own temporary directory (`IndexPolicy.record_dir`) |
| `scratch/train<label>-manifest.json` | no lander writes one | a past train's members; `prune_worktrees.py` reads the landed ones (`train_heads`) to classify the branches those trains carried |
| `units.jsonl` | the supervisor | one line per unit (section 4.5) |
| `OWNER-QUESTIONS.md` | the supervisor | questions only the owner can answer; the loop stops after writing one |
| `logs\` | the supervisor | the raw stream-json of every unit, its archived handoff, and the breaker's notes |

### 2.1 Two Claude accounts

The fix lane runs from TWO Claude accounts at once. The OPERATOR session
(`CLAUDE_CONFIG_DIR=C:\Users\brent\.claude-acct2`, account 2) runs the loop, every Opus and Sonnet dispatch and the
landings; the MYTHOS session (the default config dir, account 1) keeps the Mythos work. So the account is a PARAMETER of
every coordination tool, never an assumption:
- **One resolver.** `account.py` is the only code that knows where Claude keeps its own files: the config dir is
  `CLAUDE_CONFIG_DIR` or `~/.claude`; the global config that names the signed-in account (`oauthAccount.accountUuid`) is
  `<config dir>\.claude.json` when the variable is set and `~\.claude.json` when it is not; a repository's transcripts are
  `<config dir>\projects\<repo key>\<session>`. PowerShell callers ask it (`account.py --field config_dir`), they never
  join `$HOME\.claude` themselves.
- **The accounts table** is `model_rules.json` `accounts.list`: per account its name, config dir (null = the default)
  and weekly reset, plus any `quota` keys that differ. A config dir no row names is an error, so a third account is one
  row, and every tool picks it up.
- **Seeding a named account**: `model_rules.json` `accounts.seed` lists what its config dir carries
  (settings, plugins, skills copied from the default account when missing; the project memory junctioned to the
  default account's; the Claude in Chrome flags in its `.claude.json`; never the credentials).
  `scripts/account-profile.ps1 -ConfigDir <dir>` carries out `account.py --seed-plan` idempotently, and
  `account.py --seed-check` (run by `tooling_check.py` at every session start) says what is missing. The Chrome bridge
  is the named pipe `claude-mcp-browser-bridge-<Windows user>`, per Windows user, so one pairing serves either account.
  No unit reads the quota through it: the meter is the status line's cached `rate_limits` (section 8).
- **The auto-memory index is capped**. `<config dir>/projects/<main checkout's repo key>/memory/MEMORY.md`
  is in the turn-1 request of every agent and re-read on every turn of every session, so it holds only the anchors, the
  START HERE lines (`start-session.ps1` restarts read them) and the standing rules, under 6,000 chars; each dated
  decision, resume note and lane handoff is one line in `project_history_index.md`. `account.py --memory-index` prints
  the size (exit 1 over the cap) and `session_probe.py` shows it at every start, because a cap nobody sees drifts back.
- **Telemetry is per MACHINE.** Every account's user settings export to the one sink (`otlp_sink.py`, 127.0.0.1:4318,
  `~\.claude\telemetry`), and each `api_request` event names its account in `user.account_uuid`. A consumer that needs
  one account's spend filters on it (`budget.py`, `usage_report.py --account-uuid`). The sink answers HTTP/1.1 and keeps
  an exporter's connection open between exports, so the host holds one connection per exporting process, never a
  connect and a TIME_WAIT entry per export.
- **Coordination state is per account where it belongs to the account**: readings (`account` field), the published
  ledger artifact (`ledger-published.json` `accounts.<name>`, section 14). The STOP files are scoped by fleet, not by
  account (section 4.6). The two sessions pass work through `E:\COBOL-coord\mailbox` with `mailbox.py` (section 15).
- **Every branch has one owning account** (owner decision: each account runs its own branches start to finish).
  The account is its lane, `operator` or `mythos` (`mailbox.account_lane`: the config dir `operator-session.json`
  names is `operator`). `make_dispatch_specs.py` writes the dispatching lane into the dispatch ledger entry and into the
  spec, the implementer writes it into its report's Status line (`**account:** `<lane>``; a finisher keeps it), and a
  train's report carries its members' one owner (`train.train_owner` refuses a train of two accounts' branches). The one
  reader is `scripts/orchestrator/owner.py` (`Accounts.owner`): the report's account field, else a train's members' owner,
  else the lane of the ledger group that is the report's own dispatch (its `w<wave><letter>` slug, its lead among the group's notes; a wave number alone attributes nothing), else UNKNOWN, which every lane refuses loudly with the remedy and
  never reads as its own. The branch survey reads another account's branch OTHER ACCOUNT and an unknown one OWNER UNKNOWN
  (4.9 step 2), and no review, train or landing lane and no planned finisher of this account acts on either (4.9, 4.9.1,
  9, 17.1, 17.6).
  `enqueue.py land` reads no owner: an account's own hand
  landing is never blocked.
- **A note can be claimed before any dispatch**. `owner.py --claim PB#### --reason "<why>"` records the
  claim as a dispatch-ledger entry: letter `C` of a wave number of its own, the claimant's lane, `claim: <why>`, written by
  `dispatch_ledger.record_dispatch`. The other account's planner holds the claimed notes (`held_by_dispatch`, naming the
  claimant and the reason), and its renderer refuses a group on them (`in_flight_overlaps`). Both readers pass the
  claimant's own claims by (`is_own_claim`, keyed on the lane), so the claimant plans and renders them. A claim ends as a
  dispatch does: when its notes are terminal, when it is released (`plan_wave.py --release <N>c`), or when it is stale
  after `STALE_DAYS`. A note the other account already holds, by its claim or its dispatch, is refused. The progress report
  reads no claim, because a claim is not a dispatch that never started. `owner.py --claims` lists the live ones. A mailed claim is no claim.

## 3. Unit types

A unit is one fresh `claude -p` session with one prompt, one model and one exit condition. Units never chain inside
one session.

| Unit | Model | Starts when | Ends when |
|---|---|---|---|
| `wave` | Opus (the orchestrator's judgment; the implementers are routed per group by `model_rules.json`) | no DECISION row needs a judgment, nothing pending to land, and the budget says `go` | its Workflow returned (it starts no lander: the landing lane lands each DONE branch reviewed CLEAN while the wave runs, section 4.9), the ledger refreshed (`python scripts/spec/gen_ledger.py`, `references/landing.md`) and the handoff written |
| `campaign` | Opus | only with `-Cluster <lead>[,<lead>...]`: a wave-type unit is due (a handoff named `wave` or `campaign`, or nothing else fired), a lead's cluster has a ready note the planner can plan and the last wave-type unit was not a `campaign`; the ready leads take turns (section 3.2, section 9.1) | as `wave`; its prompt is `units/wave.md` with `--cluster <lead>` on the `plan_wave.py` call |
| `enqueue` | Sonnet (kb/Work PB6926: the judgment is in the reviewers and finishers it dispatches) | there is agent work (section 3.2 rule 4: a branch WAITING FOR REVIEW, or BOUNCED and no lane's, a landing lane attempt STOPPED or ENQUEUED and not yet collected), or finished branches while the lane has no current survey (a handoff that says `next_unit: enqueue` starts it only while one of these holds) | every STOPPED lane attempt has its finisher or reviewer dispatched and every ENQUEUED one its leads filed, both collected (`land_lane.py collect`; the ENQUEUED ones the unit was chosen for are collected by next_unit.py once it ends `done`), the leads filed, `prune_worktrees.py --apply` run and the ledger rendered to `{COORD}\ledger.html` (section 14). First it dispatches one read-only `cobol-reviewer` for each branch `prune_worktrees.py` lists WAITING FOR REVIEW (kb/Work PB3027); its prompt is `units/enqueue.md` (kb/Work PB3023) |
| `decide` | Sonnet | `next_unit.py` finds a PARKED row of the landing lane's survey (a DECISION row no script, finisher, lane step or job owns: the survey's `parked`), and no `decide` unit that ended `done` was given at its tip (section 3.2 rule 2) | it has acted on every row it was given, each answer changing the row's state: LAND (`enqueue.py land`), FINISH (a finisher job of the lane, `jobs.py decide`, which the lane closes when it returns DONE; DESIGN-landing-pipeline.md section 7.5), ABANDON (`land_lane.py abandon`, the one writer of an abandon record), or an owner question; handed off with `next_unit` null; its prompt is `units/decide.md` |
| `owner-question` | none | a handoff carries `owner_question` | immediately: the supervisor appends the question to `OWNER-QUESTIONS.md` and STOPS; it never guesses and never starts a session for it |

Fable is never selected: the supervisor refuses any model name other than `opus` and `sonnet` (owner decision:
Fable only with explicit approval per dispatch, which an unattended loop cannot obtain).

> ⛔ **The landing is a script (owner decision, kb/Work PB3023; the design is `DESIGN-test-build-ci.md`
> §3.17, the SSOT for it).** The supervisor's LANDING LANE (`land_lane.py`, section 4.9) runs
> `scripts/orchestrator/enqueue.py land` for every WAITING TO LAND branch, in harm order, beside whatever unit runs: it merges `origin/main` into the branch, runs the gate on both hosts under
> the shared gate slot, stamps the DEVLOG entry, runs the DEVLOG-entry, oracle and R3 partition checks, opens the
> branch's pull request and adds it to GitHub's merge queue (main moving during the gate is merged in again, without a
> second gate; while `ruleset.py check` does not report the queue ACTIVE it refuses before merging or gating anything,
> and there is no other path onto main, §4.7). The `enqueue` unit (`units/enqueue.md`) keeps the
> judgment: its turns are the review dispatches, the `cobol-finisher` dispatches for the lane's STOPPED attempts and
> the queue's bounces, the leads, the landing records and the handoff. A `wave` unit ends when its Workflow returned: it starts no lander and lands no train.

### 3.1 How a Workflow in flight constrains unit boundaries

A Workflow lives inside its `claude` process and dies with it. So a `wave` unit is NOT bounded by its own context:
it stays alive until its Workflow has returned. Its context stays small anyway, because the Workflow's agents return
pointers (the rolling wave's `summary` is capped at 900 characters and the forensic detail is in the report files),
and the unit polls nothing (it waits for the Workflow's completion signal).

If a wind-down is signalled while a Workflow runs, the unit does NOT end the session: supervising the fleet is its
current step, so it waits for the Workflow to return, writes a handoff that names every unlanded branch, worktree and
report (`next_unit` null), and ends. Whether the FLEET stops is the supervisor's decision, never
the unit's (section 4.3): for the SOFT context cap it sends `STOP-UNIT` only, the fleet finishes its work and the
landing lane keeps landing every branch reviewed CLEAN; for the owner's `STOP` or the HARD context cap it also creates the loop's fleet stop `{FLEET_STOP}`
(`scratch\STOP-loop`), so every implementer it dispatched checkpoints and returns `SPLIT` and every lander finishes or
abandons its train at a cluster boundary. No unit rebuilds the state afterwards: the branch survey classifies every
branch the fleet left, the next wave's planner continues each SPLIT branch as a finisher from its stamped `STATUS.md`
(`status_delta.py`), and the lanes review and land the finished ones.
A kill (after `-GraceMinutes`) is the last resort, and it loses only uncheckpointed agent work: every agent
checkpoints with WIP commits and a stamped `STATUS.md`.

**The alternative, described and NOT built:** run each implementer and lander as its own headless
`claude -p --agent cobol-implementer` process in its own worktree, with the supervisor as the pool. A unit could
then end at any time without losing a running agent, and the orchestrator's session would only plan and judge.
Its costs: the supervisor must re-implement the rolling pool, the same-file successor rule, the train assembly and
the stall ceiling that `wf_rolling_wave.js` already has; the structured return schema becomes a file contract; and
`dispatch_guard.py` cannot see a dispatch it does not mediate, so the wind-down refusal moves into the supervisor. It
becomes worth building when measurement shows wave units being killed with work in flight often enough that the
lost agent work exceeds that cost. Open decision D3.

### 3.2 The deterministic choice of the next unit

`next_unit.py` reads the operator's pending steer (`handoff.operator.json`, section 4.8) and the newest valid handoff
(`handoff.last.json`) and applies these checks in order; the first that fires wins:

0. The operator's steer names `next_unit` → that unit, and the JSON carries `"operator": true` so the supervisor consumes
   the steer when it starts the unit. It outranks every rule below, an unanswered `owner_question` included: the
   operator is the one actor that sees the whole machine (the loop, the attended landings, the owner's answers).
   `orchestrate.ps1 -Unit` is a steer like any other (section 4.8).
1. The handoff carries `owner_question` → `owner-question` (stop).
2. PARKED rows → `decide`, naming them in `decision_rows` as `branch@tip`. The rows are the
   landing lane's current survey (`land_lane.view`, younger than `land_lane.SURVEY_MAX_AGE_MIN`; with no current
   survey no row is read and the choice says so in `survey`), sorted by `next_unit.triage`, the one reading of it:
   another account's row is never classed; a row an abandon record ends (the landing lane's, or a kb/Work note's line)
   is the housekeeping's (below); a
   row a finisher answers (`prune_worktrees.finisher_answers`: review FINDINGS at its tip, or a branch the planner
   continues, `reports.planner_continues`: an unfinished report, `reports.unfinished`, the planner's own rule, whose
   lead note is still open, or no report and commit subjects naming an open note) asks nothing; nor does a row a job
   has (`jobs.holding`, read from the job records: the `decide` unit's FINISH) or one the survey does not read
   `parked` (a finished branch whose tip is past its report's head, which the landing lane closes:
   DESIGN-landing-pipeline.md sections 7.4 and 8.3); a row that a `decide`
   unit which ended `done` was given at the same tip (`units.jsonl` `decision_rows`) is HELD: every answer of that
   unit changes the row's state (LAND runs `enqueue.py land`, FINISH starts a job that has the row until the lane
   closes it, ABANDON writes the record), so a row still DECISION at that tip is a failed answer; the choice names it
   in `held`, the supervisor says it at every choice and puts it to the operator through the mailbox once per row (`Send-Held`), and no unit is asked about
   it again at that tip; every other PARKED row is asked. A commit on
   the branch makes it a new question. A failed or killed decide unit answered nothing, so its rows are asked again.
   This rule outranks a handoff's named unit: units name `wave` in nearly every handoff, and a judgment owed on a
   branch must not wait behind them. A unit never names `decide` (`handoff.schema.json`); the operator may steer one.
3. The handoff names `next_unit` → that unit. A wave-type unit (`wave` or `campaign`) names only a WAVE: with
   `--cluster` the campaign rule at the end of this list decides which lane it runs, and the handoff's reason is kept
   in the choice's reason: the alternation is the supervisor's rule, not the model's. A handoff's
   `enqueue` is a REQUEST, not an order: the landing lane lands and the review lane reviews beside
   every unit, so `enqueue` is the one unit whose work the lanes own, and rule 3 runs it only while rule 4 finds
   agent work (the choice's reason then names both the handoff and the work). Otherwise the handoff's `enqueue` is
   declined and the choice falls through to rules 4 and 5, its reason saying so. `next_unit.py --enqueue-chains` is
   the drift measure: it prints every run of two or more consecutive `enqueue` units in `units.jsonl`,
   so a chain is a regression. As it chooses, `next_unit.py` also names a STALL (`stall`): the last
   `STALL_WINDOW` (6) units of `units.jsonl` all ended `done`, each in under `STALL_MAX_S` (300 s), and were at most
   `STALL_DISTINCT` (2) distinct unit types (types, not reasons: a reason names the note ids of the moment).
   `raise_stall` writes it to the running account's inbox as one `loop` question, cut to the mailbox's body limit and
   not repeated while it stays open; closed while the stall lasts, the next choice names it again. A message that
   cannot be written is said on stderr. A named stall also HOLDS the loop (`hold_for_stall`): while `stall` holds, the
   choice is `idle` unless something it reads has changed since the hold was taken (`stall_inputs`: main's commit, the
   register's files and the dispatch ledger, kept in `<coord>/stall-hold.json`); a change lets one unit run, and a no-op
   one takes the hold again at the new inputs. An operator's steer is never held. A question alone left the loop
   choosing the same no-op campaign unit six times in 30 minutes, each re-running the planner.
4. AGENT WORK for the enqueue unit → `enqueue` (`land_lane.agent_work`): the landing lane's survey
   (younger than `land_lane.SURVEY_MAX_AGE_MIN`, 30 min) lists a branch WAITING FOR REVIEW, or BOUNCED while the lane
   is neither landing it nor re-armed to (its finisher resolved it with no commit) and no review lane finisher takes it
   (a DIRTY or foreseen conflict; a BOUNCE stop, `land_lane.bounce_stop`, whose red HELD for its cause's fix is the
   operator's alert instead), or a lane attempt STOPPED or
   ENQUEUED is not yet collected (its finisher or reviewer, its leads, its landing record). A row the survey reads
   STOPPED counts through that attempt, never by its state: once collected its owner is already dispatched. The
   ENQUEUED attempts an enqueue unit is chosen for are collected at the NEXT choice when that unit ended `done`
   (`next_unit.py` snapshots their ids as it chooses the unit, with the identity of the handoff file it chose after,
   and `settle_enqueue_snapshot` collects them only once that file has changed, so neither one queued while the unit
   ran nor a dry or hand run of `next_unit.py` during the unit collects anything; the supervisor still calls no lane
   script): the unit reads each one for leads, and one that found none to file collected none, which left
   them agent work and chose the same unit again. The
   lane lands every WAITING TO LAND branch itself (section 4.9), so a handoff's `DONE` branches alone start no enqueue
   unit, unless the lane has no current survey (it is not ticking; the enqueue unit's step 3 ticks it)
   (`test_orchestrate_campaign.ps1` 8f). No landing waits for another: GitHub's merge queue orders main (section 4.7).
5. Otherwise → `wave`.

A unit that failed, ended `split` or died, a dirty main checkout and a branch committed since the last unit started
are not reasons for a unit: the survey classifies every branch those leave, the planner continues a SPLIT one, the
lanes take a finished one, and the main checkout's edits are the attended session's (adopt_main.py keeps a busy
checkout and says so). An LLM session spent on any of them only rebuilds the state a script already reads.

**The housekeeping.** Every choice but an owner question carries `housekeeping`, from the same triage:
`{landed: N, shelved: N, abandon: [branch, ...]}` when the survey holds LANDED rows, SHELVED rows (a train that is over;
one whose own commits a member still takes is kept and not counted: DESIGN-landing-pipeline.md section 7.4) or
DECISION rows a kb/Work note records ABANDONED, else `{}`. The supervisor runs `prune_worktrees.py --apply --brief
--no-fetch [--abandon B ...]` before the unit starts (`Invoke-Housekeeping`): prune keeps a LANDED or SHELVED row
touched within `--min-age`, refuses a dirty or unrecorded abandon, and says each; a housekeeping that fails is said and
the next choice asks again. A dry run says what it would run.

A stale ledger page is not a reason for a unit either: a headless unit cannot publish it (section 14).

No rule chooses a unit to read the quota meter: `budget.py` anchors on the status line's cached `rate_limits` (section 8), and no unit opens the usage page.

**The campaign rule** (`--cluster <lead>`, repeatable: the supervisor's `-Cluster`, section 9.1) decides the lane of
every wave-type choice, from rule 3 or rule 5: `campaign` when a lead's cluster has a ready note (`work.py`'s
`cluster_order`) that the PLANNER can plan and the newest `wave` or `campaign` line of `units.jsonl` is not a
`campaign`, so campaign waves alternate with fix-lane waves; otherwise `wave`. THE ONE PREDICATE OF PLANNABLE WORK is
the planner's (`plan_wave.plannability`, read from a `plan_wave.py --cluster <lead> --dry-run` plan by
`plan_wave.plannable_cluster`): a lead whose plan places no group (every ready note awaits landing on an unlanded
branch, waits on a same-member collision with running work, or is held by a dispatch, a blocker or an examination) is
`waiting`, whatever the register says, and its `waiting` reason carries the planner's own (counts of the notes awaiting
landing and waiting); the chooser holds no copy of the planner's holds. The leads are asked in turn order, only while a
campaign unit could run (never after a `between` choice, never of a lead behind one that runs), and the run costs the
planner's git reads, minutes on a busy tree, against the Opus unit it saves. A planner that cannot read the work (a
stale checkout, a failed run) says so on stderr and in the choice's reason, and the register alone decides that lead.
`--work` is a fixture register the planner cannot read, so with it the register alone decides. The fix lane's own
`wave` choice is not asked. Under the operator's CAMPAIGN-ONLY steer (section 4.8,
`<coord>/campaign-only.json`) no fix-lane wave runs: a ready lead gets `campaign` whatever ran last, and
a choice with no ready lead, or with no campaign lane at all, is `idle` (the supervisor waits `-IdleSeconds`, default
600, with the landing and review lanes ticking, then chooses again); a DECISION row, enqueue and an owner question
still outrank it. Among several ready leads the one whose own last `campaign` line is
oldest (never run counts as oldest; ties in `-Cluster` order) takes the turn, and the JSON names it in `cluster`. A
wave-type choice also carries `campaign` for the lane as a whole: `run`, `between`, `waiting` (no lead has a ready
note the planner can plan), `landed` (every lead's cluster is landed or retired) or `unknown`. An `enqueue` choice (rule 3 or 4) stays `enqueue`
in the campaign lane too. With `--cluster` EVERY choice but an owner
question carries `campaigns` (`{lead: ready | waiting | landed | unknown}`; the supervisor ends a lead's lane at
`landed`, runs the fix lane alone once no lead is left, and records the map in that unit's `units.jsonl` line) and
`starved`: each lead whose ready note has waited through MORE THAN ONE wave-type unit since its own last campaign
wave, with `hours`, `waves` and `last_campaign_at`, which the supervisor logs as `campaign <lead> ready for N h (W
wave-type unit(s)), last campaign wave at T`. The measure walks `units.jsonl` back from the newest line and stops at
the lead's own campaign line or at a line that did not record the lead `ready`, so a gap in the record
under-reports and never over-reports. Without `--cluster` the output is
byte-identical to the fix lane's (`test_orchestrate_campaign.ps1` 8b and 8c).

## 4. The supervisor loop (`orchestrate.ps1`)

Parameters: `-DryRun` (prints the budget decision, the unit it would run and the exact `claude` command line, then
exits; it starts nothing and, past a hold, says what it would run after it), `-ClaudeExe` (the executable; a test
seam pointing at a fake that emits canned stream-json, not a wrapper; a `.ps1` or `.cmd` is launched through its
shell), `-CoordDir`, `-RepoDir` (default the repository containing the script), `-MaxContextTokens` (the SOFT
context cap, default 200000) and `-HardContextTokens` (the HARD cap, default 500000; section 4.3), `-MaxUnits` (default unlimited), `-PermissionMode` (default `bypassPermissions`), `-GraceMinutes` (default 30; a `wave` or `campaign`
unit gets three times this, because a lander train must be allowed to finish), `-Unit` (the first unit: written as the operator's steer through `steer.ps1`, section 4.8; a dry run writes it into its own directory under the coordination directory, section 4.8), `-Cluster <lead>[,<lead>...]` (the campaign lanes, section 9.1: comma-separated because `pwsh -File` passes `-Cluster A,B` as one string; each validated at start), `-ConfigDir` (the Claude account the loop spends, section 2.1: default `account.py`'s resolution of `CLAUDE_CONFIG_DIR`; an unknown dir exits 2 before anything starts; every child runs with exactly that account's `CLAUDE_CONFIG_DIR`, unset for the default account; the log header and every `units.jsonl` line name the account), `-Watch` (section 13), `-Python`, and the
test seams `-TelemetryDir` (passed to `budget.py`), `-WorkDir` (the register `next_unit.py` and `work.py` read for `-Cluster`), `-IdleCloseSeconds` (default 20, section 4.6), `-CheckpointSeconds` (default 300, section 5.1), `-LandLaneSeconds` (default 300: how often the supervisor ensures the landing driver; 0 starts none, section 4.9) and `-FastFailSeconds` (default 120; a unit under it fails only without a `done` handoff) and `-BackoffBaseSeconds`
(default 60), `-GhExe` (the GitHub CLI `adopt_main.py` asks for CI's state of main; a test seam, section 4.10) and the restart's carried counters `-CarryFailures` and `-CarryRan` (set by the supervisor re-executing itself, never by hand, section 4.10). Exit codes: 0 stopped (`STOP`, `-MaxUnits`, `stop-week`, `-DryRun`), 3 another instance runs,
4 circuit breaker, 5 an owner question is waiting, 2 `-Cluster` names no cluster any kb/Work note names (or `-Unit campaign` without `-Cluster`).

Each iteration, in this order:

1. **Single instance.** `orchestrate.lock` is created atomically holding the PID, its start and the supervisor's
   account lane (`owner.py --lane`). An existing lock whose PID is a
   live process that started no later than the lock's `started_at` refuses the start (exit 3); a lock whose PID is gone,
   or names a process that started after the lock (a reused id: Windows hands an exited supervisor's PID to the next
   process), is stale and is taken over. `LoopLock.psm1` holds the rule for `orchestrate.ps1` and `stop.ps1`, and
   `coord.lock_held` for the Python readers. As the supervisor ends, or hands the loop to its restart, it moves the lock
   to `orchestrate.last.json`, so the lane that last ran the loop outlives it (`coord.loop_lane`).
2. **STOP.** `STOP` in the coordination directory (or the owner's global `scratch\STOP`) ends the loop (exit 0), and it does so ASAP WITHOUT LOSING WORK
   (owner decision: "close down work asap when needed without losing any"). Between units the loop ends at once;
   a hold or a backoff is interrupted within a minute; a RUNNING unit is wound down by the supervisor itself, not left
   to finish: it creates `STOP-UNIT` and the loop's fleet stop `scratch\STOP-loop` (section 4.6), every agent it dispatched checkpoint-commits its WIP and returns
   `SPLIT`, the unit writes a handoff (naming every branch, `next_unit` null), and only then does the loop end. A
   unit that ignores the wind-down for `-GraceMinutes` is killed (the last resort, losing only uncheckpointed agent
   work). The owner runs `pwsh scripts/orchestrator/stop.ps1` (`-Status` to watch, `-Clear` to run again); the loop
   deletes nothing of the owner's, so `STOP` stays until cleared and the logon start honours it.
3. **Circuit breaker.** Three consecutive units that end in under two minutes or with a nonzero exit or an invalid
   handoff stop the loop (exit 4) and write `logs\BREAKER-<time>.md` plus an `OWNER-QUESTIONS.md` entry naming the
   three units and their logs. Between failures the loop backs off 1, 2, 4 minutes (exponential, capped at 30).
4. **Budget.** `python scripts/orchestrator/budget.py --json` decides: `go` continues; `hold-session` sleeps until
   the session reset it reports; `hold-day` sleeps until the next pacing day, 5 minutes after the account's weekly reset time of day (account 1 10:05 UTC, account 2 17:05 UTC); `stop-week` ends the
   loop. Sleeps wake every minute to honour `STOP`.
5. **Next unit** (section 3.2): the operator's steer first (validated again here: a hand-edited invalid one is moved to
   `logs\<time>-handoff.operator.invalid.json` and said, never ignored in silence), then the last handoff and the
   deterministic checks.
6. **Run it**: `claude -p <prompt> --model <unit model> --permission-mode <mode> --permission-prompts none
   --output-format stream-json --verbose --session-id <fresh GUID>` from the repository root. The prompt is `units/common.md` followed by `units/<unit>.md` (`units/wave.md` for a `campaign` unit), with the substitutions `{COORD}`,
   `{HANDOFF}`, `{STOP_UNIT}`, `{PREV_HANDOFF}`, `{SCRATCH}`, `{FLEET_STOP}`, `{GLOBAL_STOP}` (section 4.6), `{TASKS_DIR}`, `{CLUSTER_ARG}` (` --cluster <lead>` for a `campaign` unit, empty otherwise). No
   substitution carries borrowed days: the `wave` unit's `plan_wave.py --from-budget` reads the owner's grant from the
   coordination directory, as the supervisor's gate does (section 8), so both see the same allowance. The stream goes to `logs\<time>-<unit>.jsonl`,
   stderr to `logs\<time>-<unit>.stderr.txt`.
   While it runs, the supervisor reads every `assistant` event's `usage` (counting each message id once: the
   stream repeats a call's usage on each content block) and keeps the running context estimate =
   `input_tokens + cache_read_input_tokens + cache_creation_input_tokens` of the LATEST call (the size of the
   context the model just read). Only the unit's OWN messages count: a subagent's messages stream into the same log
   tagged with `parent_tool_use_id`, and that transcript is bounded by its own `maxTurns`, so the supervisor records
   them as `peak_subagent_context` and never winds the unit down for them (a lander subagent legitimately reaches
   200k+ while the unit that dispatched it sits near 100k). It applies the context policy of section 4.3: past
   `-MaxContextTokens` it creates `STOP-UNIT` only; past `-HardContextTokens`, or when the owner creates `STOP`, it also
   creates the loop's fleet stop `scratch\STOP-loop`, and only after that does the grace period run, after which it kills
   the process tree. The unit's session carries `COBOL_LOOP_UNIT=<unit type>` (`coord.py` `LOOP_UNIT_ENV`), so
   `dispatch_guard.py` knows a loop unit and refuses its fleet launch once `STOP-UNIT` exists.
   **The supervisor, not the model, decides when the unit is over.** The prompt is the first stream-json message
   (`--input-format stream-json`) and stdin stays open, because a one-shot `claude -p` waits for background tasks after its
   model ends a turn only up to `CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS` (600 s) and then terminates them (`stderr`: "Background tasks still running after 600s; terminating"). With
   stdin open the session never enters that exit wait, and a background task's completion notification wakes the
   model after `end_turn` (probed twice: ended 16.8 s, woken 41 s; and with the ceiling set to 5 s, woken at 30 s and
   still alive, so the ceiling does not apply to an open stdin). The supervisor
   tracks `result` and `system/background_tasks_changed` events and closes stdin when the model has ended a turn, no
   background task runs and the stream has been quiet for `-IdleCloseSeconds` (20; a task's completion event arrives
   just after its list empties, so the close waits). `units/wave.md` also tells the model to wait with foreground
   calls on the Workflow's task-output file (`{TASKS_DIR}`), a second line of defence, never the only one.
7. **Validate the handoff** against `handoff.schema.json` (`Test-Json -SchemaFile`). Missing or invalid counts as a
   failure for the breaker; the supervisor synthesizes the handoff (section 5.1) and `next_unit.py` chooses as always.
8. **Record** one line in `units.jsonl`: `{unit, reason, model, session_id, started_at, ended_at, duration_s,
   exit_code, handoff_outcome, next_unit, failed, log, calls, input, output, cache_read, cache_creation,
   peak_context, peak_subagent_context, cost_usd, stop_unit_sent, fleet_stop_sent, wind_down (null, context-soft,
   time-soft, context-hard or stop), fleet_at_wind_down, killed}`, plus, with `-Cluster`, `cluster` (the lead a `campaign` unit ran)
   and `campaigns` (each lead's lane state at this choice), which `next_unit.py` reads back for the campaign turns and
   the starvation measure (section 3.2). This is the per-unit cost record the cost
   law is refitted from. An owner question in a valid handoff then stops the loop (exit 5).
9. **Loop**, until `-MaxUnits` units have run.

### 4.1 What every unit prompt says

- Load the `session-start` skill first; read the previous handoff the prompt names. A unit loads those skills only
  (`workstream` where its own text says so): never the public base `agent-fleet`, whose 4.5K tokens would ride each of
  a unit's about 45 turns. The `workstream` overlay orders no base load; it names the reference file each unit kind
  reads once (`units/common.md`; `check_practices.py` `overlay_problems`).
- Before EACH new step, check for `STOP-UNIT`; if it exists, finish the step, write the handoff and end (for a
  `wave` with a Workflow in flight: section 3.1).
- End by writing `{HANDOFF}` that validates against `handoff.schema.json`.
- A decision that only the owner can make ends the unit with `outcome: owner-question` and an `owner_question`;
  never guess (CLAUDE.md rule 7, the owner-decision protocol).
- Forbidden to every unit: the WSL lifecycle commands `wsl --terminate`, `--shutdown`, `--update`, `--export`,
  `--unregister` (they kill every other session's Linux gate). Land only through
  `python scripts/orchestrator/enqueue.py land <branch>` (the landing lane, section 4.9; main refuses a direct push).
- A `wave` unit loads the `workstream` skill before the Workflow call (its procedure; no hook requires it),
  runs `plan_wave.py`, which renders the specs with `make_dispatch_specs.py` and runs `check_practices.py`, then
  starts `wf_rolling_wave.js` with the args file `plan_wave.py` wrote.
- A role's turn cap has ONE home, the `maxTurns` of its `.claude/agents/<role>.md` (the number the harness enforces). `make_dispatch_specs.py` renders the implementer's into every spec's `Turn cap` line
  (`coord.agent_turn_cap`), the implementer spec template types no number, and `check_practices.py` (`turn_cap_copies`, in the
  gate's FLEET PRACTICES audit and CI) refuses any other statement of a cap that differs from its role's `maxTurns`.

### 4.2 Permission mode under a headless session

The repository's hooks stay the real guard under any `--permission-mode`: `forbidden_commands.py` refuses the
forbidden git and shell shapes, `dispatch_guard.py` refuses a loop unit's fleet launch after `STOP-UNIT`. `--permission-prompts none` makes anything that would prompt a denial instead of
a hang. The default mode is `bypassPermissions` (decision D1, owner decision: allowed for the COBOL work). With prompts
gone, the hooks above are the only guard, which is why the WSL lifecycle commands are blocked by `forbidden_commands.py`
(decision D4) and why a hook's block is the rule speaking, never something a unit routes around.

An ATTENDED session is started by `scripts/start-session.ps1` with `--dangerously-skip-permissions` (owner decision), i.e. `bypassPermissions`. A session started any other way runs in its account's `permissions.defaultMode`
(account 2's is `auto`), whose classifier refuses a lander's direct-push landing. So
the session-start TOOLING block measures the mode (the hook payload's `permission_mode`, else the last `permissionMode`
the transcript recorded) and prints `ASK-OWNER permission mode` when it is not the owner's; and an agent refused
`enqueue.py land` hands the gated branch off as `READY-TO-LAND <worktree> <branch>` (MANDATORY-PRACTICES L13).

### 4.3 The context policy (graceful stop)

The same protocol the workflows use for their agents: a file, checked before each new step, never a kill. A cap exists
because a unit's cost per call grows with its context, so past some size a fresh unit is cheaper than continuing. But a
fleet costs far more than the unit that supervises it: a unit that passes a single cap, gets `STOP-UNIT` and the loop's
fleet stop, and then STARTS its Workflow anyway sees every implementer return `SPLIT` before any work. So the policy has two levels, and the fleet stop belongs to the higher one only:

| Level | Fires at | The supervisor creates | Kill timer | What happens |
|---|---|---|---|---|
| soft | `-MaxContextTokens`, default 200,000 | `STOP-UNIT` | none | the unit starts no new step and launches no fleet; a fleet already running finishes; the landing lane keeps landing every branch reviewed CLEAN; then the unit hands off |
| hard | `-HardContextTokens`, default 500,000 | `STOP-UNIT` and `scratch\STOP-loop` | `-GraceMinutes` (three times for `wave`/`campaign`) | as for the owner's `STOP`: agents checkpoint and return `SPLIT`, the unit hands off naming every branch |

Three mechanisms keep a just-paid fleet from being thrown away:
- **The soft cap never stops a fleet.** A unit supervising a running Workflow makes one call per wait (about every ten
  minutes), so its own context is cheap next to the fleet's; the soft cap lets the fleet finish. It needs no special
  case for the race in which the cap fires as the launch happens: whichever wins, no fleet stop is sent. The supervisor
  records whether a fleet (`local_workflow` or `local_agent` background task) was running when the wind-down fired
  (`fleet_at_wind_down`).
- **No fleet launch after the signal.** `dispatch_guard.py` refuses a `Workflow` call and an implementer or
  finisher `Agent` call from a loop unit (the supervisor exports `COBOL_LOOP_UNIT`) while `STOP-UNIT` exists; the unit
  prompts say to check `STOP-UNIT` immediately before the call. An attended session shares the coordination directory
  but never carries the variable, so the loop's signal never refuses its dispatches.
- **The fleet launch comes first** (`units/wave.md`): a wave unit does nothing but plan before its Workflow runs; a
  defect found on the way becomes a kb/Work note, and one that makes the plan unusable is that unit's whole job (fixed
  on a branch and handed off without a launch).

The numbers, measured from `units.jsonl` and the unit logs (the unit's own messages, section 4 step 6):
- context when the fleet launched, across wave, campaign and land units: 70,337 to 113,385 (a unit that did inline side work reached
  151,282, the outlier the policy removes);
- final peak of the units that completed normally: at most 137,718 (wave), land units at most 120,303; two wave units
  reached 152,067 and 164,175 and still completed their fleets;
- growth while and after supervising a fleet: up to about 94,000 (70,337 to 164,175);
- a fresh unit starts at about 55,000 to 66,000 (measured on the short units), and the model's context window is 1,000,000
  (`modelUsage.contextWindow` in every unit's `result` event).
So the soft cap is 200,000, about 1.45 times the largest normal peak (headroom for the trend), and the hard cap is
500,000: three times the largest peak ever measured, half the window, leaving room for a wind-down; a fleet launched just
under the soft cap still has more than three times the largest measured supervision growth before the hard cap.
Re-measure both from `units.jsonl` (`peak_context`, `wind_down`, `fleet_at_wind_down`) when the prompts or the model
change.

**The time cap and the progress line (the owner's fix-cycle bar).** The owner: "It's
stupid to have work running with no updates or progress for multiple hours", and "no wave may take hours;
one chain link per wave, hand off at ~60 min". Three mechanisms carry it:
- **One chain link per wave** (`model_rules.json` `wave.links_per_chain`, 1; section 9 item 4): a wave runs until its
  last group returns, so a wave plans only each chain's first link and its length is one group's.
- **The time soft cap** (`-UnitSoftMinutes`, default 60): past it the supervisor writes `STOP-UNIT` and records the
  wind-down `time-soft`, exactly as at the context soft cap: the unit starts no new step and launches no fleet, a fleet
  already running finishes and lands, and the unit then hands off. It never sends the fleet stop: a running
  implementer's work is not thrown away for the clock.
- **The progress line** (`-ProgressSeconds`, default 600): `progress.py`, started in the background like the lane tick
  (never on the event loop, never fatal), prints `PROGRESS <unit> at <n> min:` with the dispatch-ledger groups by state
  (running, QUEUED, NOT STARTED, agent ended with no report, DONE reviewed CLEAN, FINDINGS, unreviewed, other), the landings enqueued and merged since the unit started
  the oldest waiting item, the round-1 FINDINGS rate (reviewed groups whose round 1 drew findings, a CLEAN stamp at round 2 or
  later included), the minutes the merge queue sat empty in the unit's window (a landing record with no merged stamp counts
  as in the queue for at most 60 minutes after its enqueue, so a closed, never-merged record, cannot fill the
  window forever) and the OVER-SIZE count per
  wave, plus a `STALL` line for each group that STOPPED: a running group or a DONE report awaiting review with no act in the
  coordination directory for 20 minutes (`progress.group_activity`: its scratch directory and files at the top of `scratch/`
  and one level below it, where a campaign wave's groups write, its review's `review-w<wave>-<letter>` findings file and
  scratch, and its reports; a gate in its test phase and a gate waiting for a slot each write a heartbeat line to the log they
  redirect into that scratch at least every `capacity.HEARTBEAT_S` (120 s), so neither is a stall).
  A group with no report and no act is QUEUED, the rolling wave has not started it (its implementer's first act is its scratch
  directory): counted apart from running, never a stall, never over-size. A queued group of a wave that began and has shown no act
  for 120 minutes with no group running is ORPHANED (its runner is gone), and `progress.py --record` answers its dispatch with a
  `NOT STARTED` report so its notes return to the planner (`progress.answer_orphans`).
  A GROUP'S STATE COMES FROM EVIDENCE THAT AN AGENT HOLDS IT, never from the ledger record alone: the
  agent's TRANSCRIPT (`agent_evidence.group_agents`: every account's `projects/<main checkout key>/*/subagents/` transcripts
  modified since the oldest dispatch, bound to a group by the dispatch spec `msg-w<wave>-<letter>.txt` its prompt names; a
  Workflow run's `journal.jsonl` says whether the agent returned or died; its `meta.json` names its worktree). A transcript's
  mtime is an act of its group. A group whose newest agent ENDED (`result` or `failed`) more than 10 minutes ago with no
  report is ENDED, never a running STALL; a group with no transcript, act or report 30 minutes after its dispatch, in a wave where nothing runs or
  moved for that long, is NOT STARTED. Each NOT STARTED or ENDED group is mailed ONCE to its dispatching lane with its
  release command, `plan_wave.py --release <wave><letter>` (`progress.post_unstarted`; ENDED names the worktree when one
  remains, for a finisher). A release (`plan_wave.py --release`) mails EVERY lane that the released groups will never
  report (`plan_wave.announce_release`): a lane waiting on a report keeps no record the ledger could read.
  OVER-SIZE is a different finding, about the size of the work, counted and never mailed: a still-moving group past 60
  minutes (the owner's hand-off), or past the `running_limit_min:` of its campaign's lead note
  (`work.campaign_running_limit`, validated by `work.py check`), or a DONE report awaiting
  review past 15 (half the 30-minute dispatch-to-queue bar, counted from the implementer's LAST ACT: a DONE report is not a return, since
  the implementer gates the tip it reports and fills the gate line in at the verdict, so a gate holding its worktree's lock
  counts the group as running and otherwise the clock starts at the newest of the report, the worktree's HEAD log and its
  STATUS.md, `progress.implementer_activity`). Every tick also RECORDS each running group's run time
  (`progress.py --record`, `group_sizes.record`): one entry per group in the coordination directory's `group-sizes.json`,
  its notes, its campaigns (`work.note_campaigns`), its limit, the longest run seen and whether a tick counted it
  over-size (sticky; a stall is not over-size) and whether it is still running (a tick reads the whole shared ledger, so
  a group it did not see running has finished), kept 30 days after it was last seen, because the dispatch ledger drops a
  group when it lands. The planner reads it (item 3's group size). The supervisor says every line in its log, and `progress.py --post` sends
  each stalled item once to the inbox of the lane that dispatched its group (`kind: info`, `--unless-pending`, again
  only an hour later while it stays stalled: every message wakes the attended session, so a message per tick would cost
  it a turn every ten minutes for news it has). The ledger entry's `lane` (`operator` or `mythos`) is the account's lane
  (`mailbox.account_lane`, the rule `mailbox.lane` also uses) of the process that FIRST recorded the group; a group
  with no `lane` goes to the operator (the operator cannot act on the Mythos lane's agents). The stages of the bar are measured per landing by `landing_measure.py summary` (dispatch, DONE,
  review clean, enqueued, merged; DESIGN-test-build-ci.md section 3.17.5).

### 4.4 Waiting out a quota hold

The supervisor itself waits out a quota hold: `hold-day` sleeps until the next pacing day (the weekly reset time plus 5 minutes)
and continues, and `hold-session` sleeps until the session reset. The supervisor survives as long as its PowerShell
window. To survive a reboot, a Windows Task Scheduler task can start `orchestrate.ps1` at logon; the single-instance lock
makes a duplicate start harmless. No such task is registered (open decision D2).

### 4.5 Failure modes and the guard for each

| Failure | What it would cost | Guard |
|---|---|---|
| two supervisors run at once | double dispatch, id collisions, two landing lanes landing one branch | `orchestrate.lock` with a live-PID and start-time check |
| a unit crashes at start (auth, a bad flag, a hook refusing everything) | the loop spins and burns quota | the circuit breaker: three fast or failed units stop the loop and write an owner note |
| the loop keeps choosing units that end done in minutes and launch nothing (an `enqueue` unit for attempts it never collects; a wave and a campaign each planning 0 groups) | hours of units and their tokens with nothing landed or dispatched, unseen while every handoff reads `done` | `next_unit.stall`: six quick done units of at most two unit types put one `loop` question in the account's inbox (section 3.2 rule 3) |
| a unit ends without a handoff | the next unit starts blind | schema validation; an invalid handoff is a failure, the supervisor synthesizes one from the checkpoint, and the next choice reads the branch survey, which classifies what the unit left |
| a unit's context grows without bound | each call costs more than a fresh start | `STOP-UNIT` at the soft cap `-MaxContextTokens` of the unit's own messages (not its subagents'); the fleet stop and, after the grace period, a kill only at the hard cap `-HardContextTokens` (section 4.3) |
| a wind-down throws away a fleet the unit just launched | a whole fleet's launch cost for nothing | the soft cap sends no fleet stop; `dispatch_guard.py` refuses a fleet launch from a loop unit after `STOP-UNIT`; the wave unit launches before any side work (section 4.3) |
| the operator's instruction is ignored | the loop runs a unit the operator ruled out (a unit named by a synthesized handoff, then a `land` that races an attended landing) | one steering path, `steer.ps1`, validated, outranking every handoff; a hand-written `handoff.json` is archived and said (section 4.8) |
| a unit ends with a Workflow in flight | the agents die with the process | the wave unit stays alive until its Workflow returned; on a cap it stops the fleet gracefully first (section 3.1) |
| a unit guesses an owner decision | a wrong irreversible landing | `owner_question` in the handoff stops the loop |
| the quota runs out mid-week | the owner's other work (the TENET project) is starved | `budget.py`: `hold-day` at the cumulative daily allowance, `stop-week` at the weekly cap |
| the 5-hour session window runs out mid-unit | a unit killed at the limit | `hold-session` at the soft stop (`session_soft_stop_pct`, 97 %) before a unit starts |
| two sessions allocate the same id or code | a renumbering pass | `alloc.py`: one lock, reservations outside every worktree |
| two landers (the loop's and an attended one, or two trains) rebase and gate at once | the one that pushes second rebases, renumbers its DEVLOG entry and re-gates (≈ 30 min of the whole machine each time) | GitHub's merge queue orders main, and `enqueue.py land` merges a moved main in without a second gate (section 4.7) |
| two pull requests queued together stack in the other order, or both change what a landing check reads | the second merge group fails a check that passed on each branch alone (the arch-oracle baseline doubled, the DEVLOG number below the group's base), and each bounce costs a finisher, a review round and a merge-group cycle | no landing check depends on what else is queued: nothing commits a record of one tree, and a DEVLOG number is held to the tree it was stamped on (section 4.7) |
| a landing reopens a closed inventory row | silent conformance regression | `inventory_ratchet.py` (section 7) |
| the owner wants it stopped | losing agent work if the process were killed | `STOP` (`stop.ps1`): a graceful wind-down of the running unit and its fleet, a kill only after the grace period |
| a unit's model ends a turn with a fleet in flight | a one-shot `claude -p` terminates background tasks 600 s later and the fleet dies | the supervisor holds stdin open and closes it only when idle with no background task |
| a unit runs a WSL lifecycle command | every other session's Linux gate dies | the unit prompts forbid it; `forbidden_commands.py` is the hook-level guard (open decision D4: add these shapes there) |

### 4.6 Scoped stop files

One shared `scratch\STOP` would let a session's wind-down abort the OTHER session's in-flight agents, whose briefs also
name it. One session's stop must never abort another session's work, so a stop is SCOPED:

| File | Who creates it | Who obeys it |
|---|---|---|
| `<coord>\scratch\STOP` (GLOBAL) | the owner (`stop.ps1 -Global`, or by hand) | every agent of every session, and the loop (it ends) |
| `<scratch>\STOP-<scope>` (FLEET) | the fleet's own dispatcher: the supervisor's wind-down (`STOP-loop`), an attended session winding down its wave (`STOP-w<wave>`) | only the agents whose dispatch names it |

- **One definition.** `coord.py` `global_stop()` and `fleet_stop(scratch, scope)` name the files for every Python tool;
  `orchestrate.ps1` and `stop.ps1` use the same two names (`$GlobalStop`, `$FleetStop`), and `test_orchestrate_winddown.ps1` proves
  they agree (the supervisor's wind-down is exactly what `stop.ps1 -Clear` removes).
- **Every dispatch names both.** `plan_wave.py --stop-file` (default `<scratch>\STOP-w<wave>`; the wave unit passes
  `{FLEET_STOP}`, the loop's) writes `stop_file` into `groups.json` and the Workflow args together with `global_stop`;
  `make_dispatch_specs.py` renders both into every spec (and renders nothing without `stop_file`); `wf_rolling_wave.js`
  refuses args without them; the lane-3 workflows take `stopFile` and `globalStopFile`.
- **The check.** `check_practices.py` refuses a template without the `{global_stop}`/`{stop_file}` placeholders, a
  rendered spec that does not name a `scratch\STOP` and a `STOP-<scope>` file, and a groups file whose `stop_file` is
  not a `STOP-<scope>` file; MANDATORY-PRACTICES P3 states the rule and the agent definitions repeat it.
- **Clearing.** A stop a person wrote stands until a person clears it: `stop.ps1 -Clear` removes the loop's files, and
  only `-Clear -Global` removes the global one. `STOP-loop` is the supervisor's own and ends with it: it records its
  writer, the supervisor removes it at a unit's start and as it ends, and a reader that finds its writer ended removes
  it (`coord.loop_fleet_stop`).

### 4.7 No landing lease: GitHub's merge queue orders main (kb/Work PB3023)

Main takes only pull requests the merge queue tested (the ruleset binds administrators; `DESIGN-test-build-ci.md`
§3.17), so landings never race for it: `enqueue.py land` merges `origin/main` in, gates, merges main in again when it
moved during the gate (no second gate: the merge group runs the whole population on the current main), and queues one
pull request; every branch waiting to land is enqueued the moment it is ready (the landing lane, section 4.9). **Why no lease:** under the direct-push landing the push itself was serialized but a landing's ~50 minutes
of rebase, gates and CI were not, and every train landed inside that window made a waiting lander rebase, renumber its
DEVLOG entry and re-gate. A landing lease serialized landers for that; the queue makes the race impossible, so no lease
exists.

**Concurrent landings need no serialization (owner decision).** The queue builds each pull
request's merge group on every group queued ahead of it, in the order GitHub picks, so nothing the loop does may
depend on landing one branch at a time. Two landing checks could depend on it: the arch-oracle baseline (a branch that re-recorded its own would leave two in the
stacked tree) and the DEVLOG number (held above the group's base, which carries the higher numbers of groups ahead).
Both checks are designed so a branch's verdict does not depend on what else is queued (DESIGN-test-build-ci.md §3.17.2
step 4): the oracle commits nothing (a wave compares against the capture of its own base commit, so there is no
ORACLE stop, no exit 7 and no re-record for the enqueue unit to dispatch), and a DEVLOG entry keeps the number it was
stamped with (the landing lane never re-stamps a bounced branch). The landing lane therefore launches every WAITING TO
LAND branch the moment it is ready, whatever it changes.

### 4.8 Steering the loop: the operator

The attended OPERATOR session (section 2.1) sees what no unit can: an attended landing in flight, the owner's answer to
a question, a plan the owner changed. The supervisor deletes `handoff.json` at every unit start and `next_unit.py` reads only
`handoff.last.json`, so an instruction written into `handoff.json` steers nothing. There is ONE steering path:

- **`pwsh scripts/orchestrator/steer.ps1 -Unit <wave|campaign|enqueue|decide> -Reason "<why>" [-Summary "<instruction>"]`**
  writes `handoff.operator.json`: `{unit: operator, outcome: done, next_unit, next_unit_reason, summary}`, validated
  against `handoff.schema.json` (which requires `next_unit` and its reason for unit `operator`) before it lands, written
  atomically. `-Show` prints the pending steer, `-Withdraw` removes it, and `stop.ps1 -Status` shows it.
- **Precedence**: it wins the next choice over every unit's handoff, a synthesized one included, and over every
  deterministic check (section 3.2 rule 0). It may be written while a unit runs: that unit's own handoff, copied to
  `handoff.last.json` when it ends, does not displace it.
- **One choice**: when the supervisor starts the unit it chose, it archives the steer as `logs\<time>-<unit>.handoff.operator.json`
  and moves it to `handoff.last.json`, so the unit reads the operator's instruction as its previous handoff
  (`{PREV_HANDOFF}`). A dry run reads it and consumes nothing. A stop (`stop.ps1`, `-Clear`) leaves it pending.
- **No second way**: `orchestrate.ps1 -Unit` writes its first unit through `steer.ps1`; a hand-edited invalid steer is
  set aside as `logs\<time>-handoff.operator.invalid.json` with a log line; a `handoff.json` found when a unit starts
  is archived as `.handoff.orphan.json` with a log line. Writing `handoff.last.json` by hand is not a path: the next
  unit to end overwrites it.
- **The campaign-only steer** (`steer.ps1 -CampaignOnly "<the owner's priority>"`) freezes the fix
  lane while an owner priority holds a campaign: it writes `<coord>/campaign-only.json` (`{reason, set_at}`), which no
  choice consumes; `next_unit.py` reads it at every choice (the section 3.2 campaign rule), so it takes effect at the next
  choice without a restart, and `steer.ps1 -EndCampaignOnly` ends it. `-Show` and `stop.ps1 -Status` print it. A
  malformed file fails `next_unit.py` loudly rather than guess. The alternation it suspends gives a campaign every other
  wave.
- **A dry run's steer** (`orchestrate.ps1 -DryRun -Unit <u>`) is written to `scratch\dryrun-<pid>\handoff.operator.json`
  under the run's OWN coordination directory and removed with that directory when the run ends; never to the
  machine-wide TEMP, whose one shared name every other dry run on the host saw. A process-tree kill
  skips that removal, so every supervisor start (it holds the lock, so no other supervisor of the directory is alive)
  reaps every `dryrun-<pid>` directory but its own, with a log line.

### 4.9 The landing lane, run by the landing driver beside the unit (`land_lane.py`)

**Why.** A branch reviewed CLEAN lands the moment it is ready, not when the loop's NEXT `enqueue` unit starts after the
whole wave that made it ended, and implementers run while a landing gates and waits on the merge queue. The landing lane
is deterministic and runs in the supervisor, not as the wave unit's model running `enqueue.py land` as branches come back
CLEAN, which would put every landing log into a long Opus transcript.

**What runs.** The landing lane is a state machine that advances one step per tick, and ONE process runs its ticks for
the loop: the landing driver (section 4.9.2), whose `land` step is `python scripts/orchestrator/land_lane.py --coord <coord>
tick --repo <repo>`, again within 30 s while a path to main is in flight. The supervisor ticks no lane itself (a step would wait up to one `-LandLaneSeconds` period for the supervisor's timer, once per step of a path). Its one
timer, `Step-Lane`, starts `landing_driver.py ensure` as a BACKGROUND process (`Start-DriverCall` through
`Start-PyBackground`, never on its event loop and never fatal, the checkpoint's pattern, section 5.1) as
each unit starts and every `-LandLaneSeconds` (300 by default; 0 calls nothing): a driver that died is resumed within
one period, and the call records the supervisor's settings for its own account lane. **The timer is not bound to a unit**: `Step-Lane` runs from every place the supervisor waits or
loops, while a unit runs (`Invoke-Unit`), between units (the top of the loop, before the adoption and the budget read),
through a budget hold (`Wait-Until`, which sleeps no longer than the time to the next call) and through a failure backoff
(the same `Wait-Until`). `Wait-Until` checks STOP before it steps the timer, so no call starts once the loop's STOP or the
owner's global stop exists, and the driver starts nothing in a lane a stop addresses (step 3): that lane OBSERVES (4.9.2;
DESIGN-landing-pipeline.md sections 9.2 and 9.4), and so it does above its account's quota line and when the driver cannot
act as its account. The driver needs no supervisor: the supervisor's exits (STOP, the circuit breaker's 4, an owner
question's 5, `-MaxUnits`) end no driver and change no lane's mode, save that its stop addresses its own lane,
the landings it already started run on, detached, and every removal the merge queue makes is journaled as `bounced` in
`<coord>/landing/<branch slug>.jsonl` (`land_lane.journal_bounces`), watched attempt or not; `lane_health.py` prints each
open bounce with its age. The tick's step 5 closes every tip past its finished report's head (`jobs.close_tip`,
DESIGN-landing-pipeline.md section 8.3): the lane, not an agent, writes the report's head. A tick an operator or the enqueue unit runs by hand still works beside the
driver: `tick.lock`, an OS lock, lets one tick run at a time from anywhere; a second waits for it up to its bound and
then says so and does nothing (`land_lane.take_tick_lock`, DESIGN-landing-pipeline.md section 9.3). `train_lane.py step`
run by hand takes the same lock the same way.
`test_orchestrate_lane.ps1` drives a failure backoff over a fake `python` that records each `ensure` (the Nth creates STOP:
the wait ends and no further call starts), and `landing_rules.py --self-test` holds that `Step-Lane` is called from
`Invoke-Unit`, `Wait-Until` (after its STOP check) and the loop, and that `orchestrate.ps1` names no lane's script. A tick:

1. REAPS: an attempt whose detached runner is gone without an exit code is DIED; a run that ended QUEUE NOT ACTIVE
   (exit 8) writes `land-lane\HALT` and names it in the mailbox of the account running the loop.
2. SURVEYS: `git fetch`, then `prune_worktrees.live_survey` (the one production survey, open pull requests included;
   `prune_worktrees.py` and the planner's partition call the same function) and its landing order (imported, never re-parsed from text),
   written to `land-lane\survey-<lane>.json`. The survey decides a finished branch by ONE rule of three coverages, never by
   a report's age: its newest report is FINISHED (`reports.Report.finished`: DONE, or
   DISCHARGED with a HEAD past its base) and its HEAD is the tip or is followed only by mechanical commits
   (`prune_worktrees.unreviewed_since`, the review stamp's own coverage rule); its review stamp is CLEAN with the same
   coverage; and this lane's newest attempt AT THE TIP (`land_lane.view`, its head or end head) is read back: STOPPED
   at the tip reads **STOPPED** (the enqueue unit's; never WAITING TO LAND, so the table's "never relaunched at this
   head" and the survey agree), exit 0 at the tip reads ENQUEUED, and only a tip with no attempt, a running one or a
   retryable one (exit 2, 9, 8, 12, 13, 15, 16, 18, 19, or a re-arm) reads WAITING TO LAND; exit 3 is a STOP. A STOPPED branch carries the predecessors it
   contains that have no clean stamp at their tips (they read IN FLIGHT); a predecessor reviewed CLEAN keeps its own
   state and lands on its own. The commit a report describes is its header's HEAD, else the head its
   review stamp names (`reports.parse_report`, the one reader: the reviewer stamps the head it reviewed, so a header whose
   HEAD gives no sha, "see the trailing commit", does not strand a branch reviewed CLEAN at its tip).
   A report that names neither, or that a later non-mechanical commit outdates, is a
   DECISION with that evidence: its author rewrites it. `review_findings.py stamp` refuses an unfinished report (the
   rolling wave does not ask the predicate itself: it reviews nothing and hands every READY or DONE return to the
   landing driver, 4.9.2).
   The survey's LAST pass reads each row's owner (`prune_worktrees.assign_owners`, section 2.1): a row
   another account owns whose state this account would act on (READY, WAITING FOR REVIEW, WAITING TO LAND, STOPPED,
   BOUNCED, DECISION) reads **OTHER ACCOUNT**, and one whose owner cannot be read **OWNER UNKNOWN** (⛔, with the remedy),
   each keeping its own state in `own_state` and its evidence in its why; an IN FLIGHT row keeps its state, and every
   foreign row carries `foreign`, which the planner holds (section 9). `--abandon` still takes an OWNER UNKNOWN row whose
   own state is DECISION.
3. LAUNCHES, unless `HALT`, the loop's `STOP` or its fleet stop `scratch\STOP-loop` (the hard context cap), or the
   owner's global `scratch\STOP` exists, never for `STOP-UNIT` alone (the soft cap's signal to the unit, which a
   landing's own process does not touch); a running `enqueue.py land` finishes either way, it is
   idempotent: for every WAITING TO LAND row in survey order, every
   branch whose last attempt the lane may retry with its tip still that attempt's end head, and every branch the
   enqueue unit re-armed at its current tip (a BOUNCED one included), `land_lane.decide` says (never a row another account owns or whose owner is unknown: those are no candidates, a re-arm of one is held with
   its reason, and each tick says once each such WAITING TO LAND, STOPPED or BOUNCED row it passes over, `owner.passed_over`)
   whether to start `enqueue.py land <branch> --worktree <wt>`, DETACHED through `scripts/detached.py`, the one
   launch that outlives its caller (a launcher that exits at once, so no tree kill of the tick reaches the runner; its own process group or session, out of the supervisor's job where Windows allows it, and on
   Windows its own console with no window, `CREATE_NO_WINDOW`,
   which every program it starts inherits; under `DETACHED_PROCESS` each of them would open a window that takes the
   desktop's focus), its output in `logs\land-lane-<id>.log`, `<id>` being `<n>-<UTC stamp>-<branch>`
   with n the attempt's number, one past every attempt, taken under the tick lock (the order of a branch's attempts is
   their numbers', never the clock's):

| The branch's last attempt | The lane |
|---|---|
| running | waits |
| re-armed by the enqueue unit at this head (`land_lane.py rearm`) | launches, once: the launch consumes the re-arm; a re-arm whose branch moved is dropped |
| none, or at another head (a finisher's commit, reviewed CLEAN) | launches |
| `ENQUEUED` or `NOTHING TO LAND` (exit 0) at this head (`NOTHING TO LAND` is a branch that is origin/main or whose tip is already inside it: a second run after the queue merged the branch) | nothing to land: the QUEUE WATCH (step 4) follows its pull request into the merge queue |
| exit 3, the landing check's STOP (a never-carried path, such as `.claude/settings.local.json`, or a public-API baseline that lists a symbol twice; an edit meeting another branch's only warns, first ready lands) | a STOP: only a new commit clears it, so it is the enqueue unit's (a finisher), never retried at this head |
| exit 12, GATE BUSY (another gate held the worktree's gate lock: the gate driver's verdict `BUSY`, exit 3; or the branch's own gate is still running, `gate_runs.live_gate`: the worktree's gate lock is held, which a gate does until its verdict file is written and the OS drops when it dies; nothing ran and nothing is red) | retries at this head once the worktree's gate lock is free (`wait_free`); never the enqueue unit's |
| exit 15, PREDECESSOR QUEUED (the branch merged a predecessor whose pull request is still open into main, so it adds that pull request's stamped DEVLOG entry beside its own and `devlog.landing_entries` finds no single entry to title its pull request with; `enqueue.open_predecessors` names the pull requests; nothing queued, nothing red, no report line) | retries at this head once the same reader finds no open pull request owning an entry the branch carries (`wait_free`, `predecessor_free`; GitHub unreadable is not free); a predecessor pull request that closed unmerged is not open, and the same head then ends exit 6 NO ENTRY, the finisher's; never the enqueue unit's |
| exit 18, TRAIN WAITING (enqueue step 0b: READY branches wait for a train and the branch is no train, no `--lane`, no `--fix-first`, no `--solo`; nothing ran, nothing is red, no report line) | retries at this head once `train.waiting_for` finds no READY branch the branch does not contain waiting, or the branch is a train (`wait_free`, `train_wait_free`; an unreadable worktree is not free); never the enqueue unit's |
| exit 13, another `land` of the branch runs (the worktree's `land` lease is held: a hand-run `land` beside the lane's, or two by hand; nothing ran, nothing is red, no report line) | retries at this head once no landing's lease holds the worktree (`wait_free`); never the enqueue unit's |
| exit 19, LINUX WAIT, the lane's runner's own exit, never one of `enqueue.py land` (the Linux host cannot make the run the landing will ask for: the Linux tool's question answered a NOT RUN of an ENVIRONMENT cause in `gate_verdict.NOT_RUN_CAUSES`, no line of its own or nothing within its bound, no bash could ask it, or another run of the tree still held it after the runner's tries; no landing started, nothing is red, no report line) | retries at this head once the same question answers READY (`wait_free`, `linux_ready`), asked at most once a tick for every landing that waits on it (THE LINUX WAIT, below); never the enqueue unit's |
| exit 2 (main moved under every catch-up merge; or GATE NOT RUN: the gate measured nothing, for an ENVIRONMENT cause in `gate_verdict.NOT_RUN_CAUSES` — malformed shared gate settings, a host with no WSL, Python or SDK — or a BRANCH cause main fails the same way at the same step, and so writes no BLOCKED line; a BRANCH cause main does not share — the tree's gate driver, its population listing, no verdict line — is exit 5, below; or MERGE NOT COMPLETED: a clean merge of main whose ABI-pin settle the host blocked, `merge-blocked` in `gate_verdict.NOT_RUN_CAUSES` — a build output another process holds, a full disk, no SDK — no report line; the merged tree's own failure, `merge-failed`, is exit 5, below; or LINUX NOT RUN: the Linux run the landing asks for began and left neither a record nor a verdict of the branch's, and the runner started no landing, `land_lane.linux_first`), exit 9 (GitHub refused), or a DIED runner | retries ONCE at this head |
| exit 8, QUEUE NOT ACTIVE | HALT; relaunches once the operator runs `land_lane.py clear-halt` |
| exit 4, 5, 6, 7, 11, 14 (UNTESTED: no recorded GREEN local gate covers the tip, or no GREEN Linux run does for a change that touches a script), or a second exit 2 or 9 at this head | STOPPED: never relaunched at this head unless re-armed, a train's branch as any other's (no stop dissolves a train); exit 4 and exit 6 are the review lane's finishers (4.9.1), every other stop the enqueue unit's |

A run that commits (main merged in, the DEVLOG stamp) makes the survey read the branch IN FLIGHT, so a retry is driven
by the lane's own attempt record, never by the survey.

**The Linux run first** (`land_lane.linux_first`; DESIGN-test-build-ci.md section 3.15). `enqueue.py land` refuses a
change that touches a script until its worktree's Linux run is recorded GREEN at the tip, and it starts no run. The
runner of the lane's own landing asks the landing's question (`enqueue.linux_tested`) and, when the answer is a run not
yet made and no gate of the worktree runs, asks the Linux tool's question (`linux_gate_record.ready`: would the run start
now? the tool's own refusals, no gate slot, no clone) and on READY makes the run before the landing, as it does on
`NOT RUN [arguments]`, the one answer that predicts nothing of the run (the question's own argument is the one the run
is not given):
`linux_gate_record.run`, in a gate slot of the landing class, its output copied into the attempt's log. Then the
landing starts and reads the record: GREEN lands, and RED is exit 14 and a finisher's. A question the host answers no
ends the attempt exit 19 (above) with a verdict `LINUX WAIT — …` that names the tool's answer and the question that
clears it, and no landing; no finisher is sent to fix a host. A run that began and left neither a record nor a
verdict of the branch's ends exit 2 with the verdict `LINUX NOT RUN`, retried once; a second at the same head is named
in the handoff.

**THE LINUX WAIT** (`land_lane.LinuxQuestion`, `step_linux_wait`). A branch whose attempt ended exit 19 at its tip is
landed again by the tick once the same question answers READY, with no re-arm. The tick asks it AT MOST ONCE, and only
while such a branch is a candidate, in the worktree of the waiting branch asked longest ago (so one tree's own refusal
holds no other branch for good), and every waiting branch reads that answer: READY starts them all at that tick, and
each runner asks again in its own tree before its run. A NOT RUN the asked branch carries says nothing of the host: it
frees that branch alone, whose runner reads it as above, and clears no other branch's wait. An answer of no from the host writes `land-lane\linux-wait.json`
(the tool's answer, since when, the landings that wait, when each worktree was asked), and its first writing tells the
lane of the account running the loop through the mailbox, once for the outage, in the tool's own words; READY, or no
landing waiting, removes it, so the next outage is told again. `lane_health.py` prints one ⛔ line from the record (the
cause and how many landings wait), and `land_lane.py status` a `LINUX WAIT` line beside each waiting branch's own
attempt line. The question costs one run of the tool's refusals a tick while a landing waits on it (8.6 s measured on
the Windows host through WSL, DESIGN-test-build-ci.md section 3.15) and nothing otherwise; it is bounded at
`linux_gate_record.READY_LIMIT_S`, 120 s, the longest a tick waits on it.

The attempt's log has two writers: `enqueue.py land` and, after it, the runner's own end lines. The launcher opens the
log for the runner, and the runner opens it again for `enqueue.py land`, both through `detached.open_shared_log`, the one
opener of a log a process shares with its children: the operating system's own append (on Windows a handle whose only
write access is `FILE_APPEND_DATA`; on POSIX `O_APPEND`), so every handle to the log, inherited or not, writes at its
end. On Windows the C runtime's `ab` is not enough: it seeks to the end only before the writes of its own descriptor,
so a runner printing through the handle it inherited from the launcher writes at that handle's own file pointer, over
the head of enqueue's output, which the lanes read (a refused train's evidence is the refusing check's lines of the
log). No write lands over another's bytes; two writers' lines can still interleave between writes. The review lane's
runner opens its run's log the same way, and `run_probe.py` its `stderr.txt`, which takes its own timeout line after the
tree's output.

The same opener serves every file that more than one process or thread appends to, a journal as much as a log. The C
runtime's own append on Windows (`open(path, "a")`, `os.O_APPEND`) is a seek to the end and then a write, two calls that
are atomic neither across processes nor across descriptors: two writers that both seek before either writes put their
records at one offset, and the later overwrites the earlier. Bytes go through `detached.open_shared_log`; text (a JSONL
journal or ledger, a line of a report) through `detached.open_shared_text`, the same handle under a UTF-8 writer that
translates nothing (LF line ends). A record is handed over in ONE `write` call and the file is closed or flushed before
the next, so the system places it whole at the end of the file; a record written in two calls can still be split by a
neighbour's. The files are the train lane's journals (`train_state.append`, `lane_event`), the landing lane's bounce
journal, the hand journal and the lease journal (`lane_health.hand_event`, `worktree_lease.journal`), the review lane's
findings and the R2 collector's records, the dispatch partition record, the landing driver's step record, the blocked
line `enqueue.py` adds to a fix-lane report, the gate slots' wait ledger, the fuzz tools' result files and pause log,
and the telemetry sink's day file, which every request thread of the sink appends and `budget.py` estimates the quota
from. `scripts/selftests/_tree/one_opener/test_no_plain_append.py` holds the tree to it: it reads every live tool's
syntax tree and fails on a file opened for appending any other way (`open(path, "a")`, `Path.open("a")`, `os.open` with
`O_APPEND`, a logging file handler, a mode it cannot read) unless its table names the append, which it does for the
opener itself and the plain control of its self-test, the output and summary files of a CI step, a scratch fixture's own
git configuration and a test double's one planted line, each a file that no second writer appends to. The replays are
`detached.py --self-test` arm 9 (four processes and eight threads: every record whole through the opener, records lost
through the plain append on Windows) and `scripts/selftests/telemetry/otlp_sink/test_concurrent_posts.py` (eight clients
exporting to the sink at once, each over the one connection the sink keeps open for it).
The sweep reads Python. The PowerShell `Add-Content` of `orchestrate.ps1` (`units.jsonl`, `OWNER-QUESTIONS.md`: the one
supervisor instance `orchestrate.lock` allows) and of `fuzz_night.ps1` (its night's log) is outside it, each a file one
process writes.

A run that ends CONFLICT (exit 4) leaves its finisher a CONFLICT BRIEF: no file-set partition removes
every merge conflict (a declared set is a prediction), so the lane cuts what the conflict costs the finisher. The runner,
after recording the outcome, writes `<coord>/land-lane/conflicts/<id>.md` (`land_lane.conflict_brief`): the files the
verdict names, the commits origin/main gained on them since the branch's merge base (one `git log` over every file), the
notes those commits and the branch name with their status, and each note's newest report; the attempt names it
(`brief`, or `brief_error` when it could not be written, and `brief_main`, the origin/main it was computed against). The
verdict's files are read by `verdict_line.outcome_files`, the one reader of the outcome `verdict_line.conflict_outcome`
writes for `enqueue.py land` (`scripts/verdict_line.py`, the verdict line's one home). `land_lane.py conflict-brief <branch>` prints the recorded brief while the branch is at
that attempt's end head and origin/main is still `brief_main`, and otherwise computes one now against origin/main
(`git_merge.merge_conflicts`: `git merge-tree`, the merge's own definition, so a file is named exactly when git
leaves it in conflict): the case of a pull
request the queue BOUNCED as DIRTY, which no attempt recorded, or of a branch or a main that moved. The
status line of a STOPPED exit-4 attempt names the command, and the enqueue unit's step 4 puts its output in the
finisher's prompt verbatim. The lane still dispatches no model: launching that finisher the moment the stop is recorded,
instead of at the next enqueue unit, is the headless lane's second job.

4. WATCHES THE QUEUE, right after the survey and before the stops are read. `ENQUEUED` means only
   that the pull request was opened and HANDED to the merge queue (auto-merge on): GitHub queues it once its required
   checks pass. A check-run can stay `in_progress` after its Actions job completed, leaving the queue empty and the pull request
   `BLOCKED` with nothing looking. So the tick follows every pull request
   it queued as a state machine (`land_lane.watch_step`, pure) over ONE reader of GitHub's facts,
   `scripts/orchestrator/queue_facts.py`, which the survey itself reads on the same tick (read BEFORE the fetch, so a
   pull request the queue merges in between is never missing from both): one GraphQL query for the merge queue's own
   entries (`mergeQueue(branch: "main")`) and every open pull request into main with its `mergeStateStatus`, its
   auto-merge time and the head commit's check-runs, plus, for each UNRESOLVED check-run, its Actions job's own status
   from the jobs API. It keeps every context's newest check-run, read only from the newest workflow run of each workflow
   on the head (an older run of the same workflow was superseded: a reopen's run cancels it, and its cancelled `ci-gate`
   FAILS), split into the REQUIRED contexts' (the committed ruleset's: `checks`, whose failure is a red) and the others
   (`others`: the jobs `ci-gate` `needs:`, which has no check-run at all until they end). A check-run
   still in progress whose job has completed is STUCK.

| The pull request | The watch |
|---|---|
| the branch's work on main | ends (`merged`) |
| in the merge queue | `queued`, and read again on every tick: the queue can drop a pull request without merging it and without a failed run (a ruleset toggle, a dequeue), and only a watch that keeps reading sees that. The watch ends at `merged`, `left` or `alerted`, never at `queued` (`WATCH_DONE`) |
| a required check FAILED on its head, the queue removed it, or it CONFLICTS with main (`mergeStateStatus` DIRTY: no re-run or reopen clears a conflict) | ends (`left`): the survey reads it BOUNCED. A merge-group red is classified first (below): one the lane does not re-queue is a BOUNCE stop, the review lane's bounce finisher's (4.9.1), or, HELD for its cause's fix, the operator's alert; a conflict is the review lane's conflict finisher's; a required check that failed before the queue took it is the enqueue unit's finisher's |
| its head moved past the attempt's | ends (`left`): a new push is a new landing, watched afresh |
| any check on its head still running (its job too), required or not | watching: nothing is late |
| not in the queue `QUEUE_GRACE_MIN` (10) minutes after its checks' work ended (the newest check-run's end on the head, a stuck one's JOB time; the enqueue time when no check-run exists) or after the last remedy | a STALLED read, cause `stuck-check-run` or `not-queued` (for one the watch saw `queued` and finds out of the queue again, the grace counts from the last reading in the queue and read 1 is the requeue, since its checks passed and no re-run is a remedy): read 1 re-runs the workflow run of the stuck check, else of any check on the head (`enqueue.rerun_check`, `gh run rerun`; a pull request with no check-run goes straight to read 2's remedy), read 2 closes, reopens and re-queues it with auto-merge (`enqueue.requeue`, behind `queue`'s ACTIVE guard: enqueue.py stays the only file that queues; refused, touching nothing, while a workflow run on the head has not completed, since the reopen's run would cancel it), read 3 sends the lane of the account running the loop a mailbox `question` (`notify_account`) and the watch acts no more (`alerted`) |
| no pull request open and the branch's work not on main | a stalled read, cause `closed`: it alerts at once |

   Each read is recorded on the attempt (`watch`) and in `landing_measure.py`'s record of the pull request
   (`stalls`: read, cause, act, ok, time; a stall is not a bounce, which counts failed merge-group runs). A remedy
   GitHub does not answer (gh's timeout) is a FAILED read, never an exception: the remedies answer (ok, why), so the
   tick still launches its landings and the next stalled read escalates. The watch writes
   only its own field of the attempt record, through the record's one writer `land_lane.update` (re-read under the
   record's lock), so a `collect` the enqueue unit made while the tick surveyed is kept. Under a stop
   the watch reads but acts on nothing. `land_lane.py status` prints each exit-0 attempt's watch, and
   `prune_worktrees.py --brief` lists such a branch NOT QUEUED with how long it has waited, what GitHub says and the
   watch's state, the time of its last reading and whether it has ENDED (an ended watch reads nothing again, and a QUEUED reading under a pull request the survey finds out of the queue is said to be the last one, never the current state), until the queue holds it. NOT QUEUED is a pull request AT THE BRANCH'S TIP: one left at an older head
   (a finisher's fix committed locally, auto-merge still on at the old head) is the old landing's whatever that head's
   health: a red, conflicting or removed head promises nothing, and a healthy one promises only its own commits, so
   waiting on it would land the old head and leave the fix for a second landing; and the branch reads by its report again, WAITING
   TO LAND once reviewed CLEAN, so the lane's next tick lands the tip and `enqueue.py` force-pushes it onto the same
   pull request. `status`
   says of a pending re-arm whether the next tick lands it. `enqueue.py` runs no sleep loop: the landing ends at
   `ENQUEUED` and holds nothing: the tick already runs every few minutes, while a waiting landing would keep its
   runner alive for the whole CI time, and a runner that died would leave its pull request with no watcher at all. An edit meeting another branch's only warns (first ready lands), so in-flight work never stops a landing.

**What the enqueue unit keeps.** The judgment (units/enqueue.md): step 2 reads the review lane's results and holds
(section 4.9.1), step 3 reads `land_lane.py status`
(one line per branch: its latest attempt, its verdict, its log, who acts next) and sends each STOPPED attempt to a
finisher (step 4; a CONFLICT one is the review lane's) or a reviewer (exit 11), files the leads of each ENQUEUED one (step 5), completes the landing records
(step 6b) and then `land_lane.py collect`s them. A stop resolved WITHOUT a new commit leaves the head unchanged, and
the lane never relaunches a stopped or queued head by itself, so the unit re-arms it, `land_lane.py rearm <branch>
--why <cause>`: a bounce or a red its finisher attributes to infrastructure, load timing or main (once main carries the
fix), or an UNREVIEWED exit 11 whose tip step 2's reviewer has since stamped CLEAN. When
`status` says the survey is stale, the unit runs one `land_lane.py tick` itself. `next_unit.py` starts an enqueue unit only for that agent work (section 3.2 rule 4).

**The landing runs no gate**: it reads the branch's own gate record, and the merge group is the first
run of the merged tree. **Every merge-queue red is classified** before anyone is blamed: the queue
watch compares the failed run's red cases, its trx red cases and its red checks (a self-test file, an audit or another
check step that failed, read from the run's failed jobs and the self-tests' verdict files: DESIGN-test-build-ci.md
§3.17.2 step 4), with that record, re-queues a red of a pipeline class (`landing_measure.PIPELINE_CLASSES`) once
with no agent, and leaves any other red, or a second red, BOUNCED: a BOUNCE stop, whose ONE finisher the review
lane starts from the watch's record (4.9.1), or, HELD for its cause's fix, the operator's alert (`land_lane.py`,
the class section above `watch_step`; `landing_measure.py` records each).

**Measured** by `landing_measure.py summary`: DONE -> enqueued -> merged per pull request.

#### 4.9.1 The review lane beside the landing lane (`review_lane.py`)

**Why.** The landing lane starts every WAITING TO LAND branch within its tick, but a DONE branch reads WAITING FOR REVIEW
until a reviewer is dispatched, and the loop's `enqueue` unit runs only between units, which run one at a time and can
last hours. The review is a model's work, so it cannot be a script step like the
landing; it can be a script that STARTS the model, which is what the landing lane does with `enqueue.py`.

**What runs.** Right after each lane's `land` step, the landing driver (section 4.9.2) runs that lane's `review` step,
`python scripts/orchestrator/review_lane.py --coord <coord> tick --repo <repo>` as the lane's account, with the
arguments its supervisor passed (`--max-agents <-ReviewAgents> --permission-mode <mode> --claude=<piece>...`, recorded
through `landing_driver.py ensure`) while that supervisor holds the loop, else the tick's own defaults; a
process of its own, one at a time under `tick.lock`. It follows the landing tick because it reads the survey that tick
wrote (`land-lane/survey-<lane>.json` of this account, whose rows carry the report path and `conflicts`): no second survey, and
a survey older than `land_lane.SURVEY_MAX_AGE_MIN` (30 minutes; the one threshold, `agent_work` reads it too) launches
nothing and is not recorded as a tick (`last-tick.json`), so `agent_work` still reports the lane as not ticking. `-ReviewAgents 0`
(default 3) gives the supervisor's lane no review step, and `-LandLaneSeconds 0` calls nothing; the enqueue unit then takes the
survey (`land_lane.py tick`) before it ticks the review lane. The tick:

1. ADOPTS each run record the lane's directory still holds as its job (`adopt_runs`, DESIGN-landing-pipeline.md
   section 8.1) and JUDGES each ended job of the lane once.
2. Starts nothing under a stop addressed to its lane (`land_lane.loop_stop`: the owner's global stop, or the loop's STOP
   or its fleet stop for the loop's lane, the same rule the landing lane obeys) or when `budget.py` does not say `go`:
   the landing costs no tokens and ticks through a budget hold; a reviewer or finisher spends the tick's account (the
   driver runs each lane's tick with that account's `CLAUDE_CONFIG_DIR`).
3. LAUNCHES, at most `-ReviewAgents` alive at once, conflict finishers first, then refusal and bounce finishers, findings finishers and reviews in survey order. Only this account's rows are candidates: an OTHER ACCOUNT or OWNER UNKNOWN row is neither reviewed nor
   given a finisher, and the tick says once each such WAITING FOR REVIEW, STOPPED or BOUNCED row it passes over
   (`owner.passed_over`). A launch
   registers a JOB (`<coord>/jobs/<id>.json`, role `reviewer`, `conflict`, `refusal`, `bounce` or `findings`, whose exit
   is its result: DESIGN-landing-pipeline.md section 8.1) with the agent's command and its brief, and starts the job
   runner, `jobs.py run <id>`, DETACHED (`jobs.start_registered`, `scripts/detached.py`), which runs `claude -p --agent
   cobol-reviewer|cobol-finisher` in the main checkout with the prompt on stdin (the role's own definition carries its
   model, hooks and turn cap) and `COBOL_LOOP_UNIT=review-lane` (`jobs.LANE_UNIT`), the loop-session mark a unit gets
   from `orchestrate.ps1`: the agent answers no inbox, the inbox Stop hook never holds its turn end for a watcher, and
   the SessionStart hook names it no skill. Unmarked, an agent reads as the attended operator, arms the operator's
   watcher and idles past its result, holding a slot to its deadline and re-woken by every message. The runner beats the
   job's heartbeat each poll, ends the agent at its deadline (its state's row of DESIGN-landing-pipeline.md section 7.4,
   `review_lane.deadline_min`: 90 minutes for a reviewer, 240 for a finisher; STALLED) or on a loop stop (STOPPED), and
   records on the job rc, the end head and the verdict the findings file holds. A job whose runner died with no result
   is the landing lane's jobs step's (`jobs.recover`: the agent's own session resumed under the lane's preamble, at most
   twice, then PARKED), never started again from nothing.

**The lease, per branch head.** A reviewer is reviewing a head when the lane's reviewer job at that head has no
result, or ANY findings file that names the branch holds a `start` at the head with no verdict younger than the
reviewer's deadline (another
reviewer: an enqueue unit's or an operator's; the survey reads one WAITING FOR REVIEW); a verdict at the
head in any file means reviewed: its reviewer stamps the report within `STAMP_GRACE_MIN` (5 minutes), and a verdict older
than that whose stamp never came (a reviewer killed between the two), in the lane's own file or another, is stamped by the
lane (only the file's newest round; `review_findings.stamp`). A fresh report waits for nothing: no wave reviews its own branch (4.9.2, the wave's hand-off), so the lane reviews a DONE branch in
the tick that first reads it. `review_findings.rounds` is the one reader. The lane's own file is `scratch/review-<branch slug>.jsonl`. A HOLD at the head that the unit has not collected
(`review_lane.py collect`) is a lease too, and the one that covers the unit's hand-dispatched reviewer: after a torn-file
hold it records into the lane's OWN file, where `standing` grants no lease to an open round, so once the operator mends the
file the lane would read the unit's open round as its own killed one and start a second reviewer of the round. The lane waits for the unit's `collect`, whatever the hold's reason.

**Restart-safe.** A reviewer whose runner died with it is resumed in its own session by the jobs step
(`jobs.recover`); one its runner ended before a verdict (past its deadline, or an agent that exited without one) leaves
its `start` (and perhaps findings, and perhaps a cut-off last line) in the file; no hand repair follows. The next tick
reads the job ENDED with no verdict, mends a tear that is the file's LAST line only
(`review_findings.repair_interrupted_append`; any other tear is a HOLD for the operator, and a torn file is never read
for a verdict), and starts the SAME round again: `review_findings.py start` allows a second `start` of a round with no
verdict, the findings already recorded stand and count at the verdict, and the prompt tells the new reviewer to list
them (`show`) and record only new ones. Two reviewer jobs that ENDED with no verdict at one head are a HOLD, not a
third; one a loop stop ended (STOPPED) is not one of the two, for reviewer and finisher alike: the stop restarts it
however often it came. A reviewer job its recovery PARKED (its agent died three times) is a HOLD at once, naming the job
and its logs.

**Rounds.** Round 1 reviews the whole branch; a later round (the lane's file holds the previous round's verdict at an
older head) reviews the diff since that head. Blocking severities are `critical,high,medium` up to
`review_lane.REVIEW_FIX_ROUNDS` (2), `critical,high` after (a finding no finisher can answer any more is a lead).

**The findings finisher.** A branch whose review stamped FINDINGS would wait for the next wave's planner to plan its
finisher (a lane review, a train or a finisher's tip comes after its wave, and the campaign-only steer plans no finisher
of another lane). So the lane starts it, and it is the ONLY review finisher: no rolling wave reviews or answers findings
of its own. A
branch whose FINDINGS stamp covers its tip is a DECISION row; `land_lane.row_dicts` gives it a `findings_file`
(`prune_worktrees.lane_findings_file`: the DECISION, a worktree and a report, and a last verdict
`review_findings.finisher_due` accepts, that is FINDINGS with blocking findings that is not the `capped` round). The tick
launches ONE `cobol-finisher` per head for it (`plan_findings`; a finisher a loop stop cut off is started again, one that
ended with the head unchanged is tried once more, then (at once for one its recovery PARKED) a FINDINGS HOLD posted to
the mailbox that hands the branch back to
the planner: `prune_worktrees.findings_handed_back`, read by `lane_findings_file`, takes it out of the lane's rows and of
the planner's `lane_findings`, so the next wave plans its finisher with the findings
file the hold names), after the conflict finishers and
before the reviews, with a prompt naming the findings file, the round and the stop files (`finisher-brief.md`'s REVIEW
FINDINGS stop). The finisher's commits make the branch WAITING FOR REVIEW; the lane reviews that tip at once, no reviewer
starts while the branch's finisher runs, and round k+1 is the diff since the head round k reviewed, recorded in the file
whose verdict the finisher answered (`review_lane.review_file`: an older rolling wave's `review-w<wave>-<letter>.jsonl`
continues as that file's next round, so the cap counts on). The rounds cap holds: the capped round's FINDINGS (blocking
`critical,high`) is left to the planner, which plans a finisher for a FINDINGS branch only when its `lane_findings`
(`prune_worktrees.lane_findings_file`, the same function over the same survey rows) does not name it, so a branch is never
dispatched twice.

**The conflict finisher.** An exit-4 landing attempt (the branch still at its end head), or a pull request the survey
reads BOUNCED with `conflicts` (merge state DIRTY), gets ONE `cobol-finisher` per head, its prompt carrying
`land_lane.py conflict-brief <branch>` verbatim and the stop line, under the same cap
and runner as a reviewer. The lane collects the exit-4 attempt it took and no other (a DIRTY bounce's latest attempt is
the ENQUEUED one, whose leads and landing record stay the unit's); the landing lane's `agent_work` leaves the DIRTY
bounces to it. A finisher that ends with the head unchanged, or that its recovery PARKED there, is a HOLD. The
finisher's commits make the branch
WAITING FOR REVIEW, so the same lane reviews the new tip and the landing lane lands it. Its model follows the conflict
(`conflict_model`): when the dry merge leaves at most `LIGHT_CONFLICT_MAX` (3) files to resolve by hand,
not counting the files a tool regenerates (`TOOL_RESOLVED`), it runs with `--model sonnet`. It is measured against what the
brief is (`land_lane.conflict_target`: a foreseen conflict against the queued entry ahead). A larger conflict, or one
git cannot list or whose dry merge finds nothing, runs on the role's own model.

**The refusal finisher.** An exit-6 landing attempt (a landing check refused the merged head, or NO ENTRY; the branch
still at its end head) gets ONE `cobol-finisher` per head, a train's branch as any other's (DESIGN-landing-pipeline.md
section 7.4: no stop dissolves a train), its prompt carrying the attempt's verdict line and the refusing check's own
lines of its log (`review_lane.refusal_brief` over `enqueue.refusing_output`) and the stop line, under the same cap and
runner as a reviewer. The lane collects the exit-6 attempt when it starts the finisher. Its commits make the branch
WAITING FOR REVIEW, so the same lane reviews the new tip and the landing lane lands it. A finisher that ends with the head
unchanged is started once more; the second (or one its recovery PARKED) is a REFUSAL hold (`plan_stop`), and a released
train's branch is PARKED
with it (`review_lane.park_train`, `train.park_released`: each member that takes the train's own commits turned back
under `## Train PARKED`, then the report shelved under `## Parked`, so the next train carries the other members;
DESIGN-landing-pipeline.md section 7.4).

**The bounce finisher.** A pull request the landing lane queued whose queue watch ended at a merge-group red the lane
does not re-queue (a BOUNCE stop, `land_lane.bounce_stop`: the survey reads it BOUNCED, not DIRTY and with no foreseen
conflict, at the head the latest landing attempt queued; DESIGN-landing-pipeline.md section 7.4) gets ONE
`cobol-finisher` per head, a train's branch as any other's, fixed on the train's own branch. Its prompt carries the
bounce's own record verbatim (`review_lane.bounce_brief`: the attempt, the watch's last reading, each merge-group red's
run, removal, class, why and act, and the failed run's results in `gate_host.CI_BOUNCE_RESULTS` with the run their
provenance marker names), under the same cap and runner as a reviewer. Starting it collects nothing: the ENQUEUED
attempt's leads and landing record stay the enqueue unit's. Its recovery is the refusal finisher's (`plan_stop`): a
finisher that ends with the head unchanged is started once more, and the second (or one its recovery PARKED) is a
BOUNCE hold, which parks nothing:
a train dissolved for a red its Windows gate cannot see would be built, gated, reviewed and bounced again, so it stays
held, a train, until the enqueue unit or the operator re-arms it (`land_lane.py rearm`). A red HELD for its cause's fix
(`HOLD_BOUNCE`) gets no finisher: it waits for that fix on main, the operator's alert.

**A finisher's work is published before it counts.** A finisher is told to push its commits to the branch
(`finisher-brief.md` step 4: `git push origin <branch>`, never main, never forced), and the lane does not take its word. A finished
CONFLICT, REFUSAL, BOUNCE or FINDINGS job that moved its branch's head is checked on every tick until `origin/<branch>` holds the end head
(`review_lane.publication`, the one predicate: PUSHED, AHEAD, BEHIND, DIVERGED, UNPUBLISHED, UNKNOWN; `status` asks the same
function, and both read its answer through `Publication.published`): PUSHED and BEHIND (origin holds the end head under later
commits, as after the landing lane's merge of main and DEVLOG stamp) need nothing, nor does UNPUBLISHED (origin has no such
branch, a review finisher before its first landing); AHEAD (a fast-forward) is pushed by the lane (`push_tip`: plain, never
forced, never main) so the review and the landing read the new tip; DIVERGED and UNKNOWN are a HOLD (kind conflict, the
operator mailed) naming both heads. The job's `published` field ends the check. The same tick runs the stall detector (`stalled`): a branch the survey reads WAITING FOR REVIEW, STOPPED,
BOUNCED or a findings DECISION that stands at one head and state for `IDLE_ALERT_MIN` (60) minutes with no lane agent running
and no open hold is printed and mailed once per head; `review-lane/idle/<slug>.json` records only when it was first read so.

**What stays with the enqueue unit.** `review_lane.agent_work` is `next_unit.py`'s second reader (rule 4): the lane's
uncollected HOLDS (each names the findings file a hand-dispatched reviewer records in), and, while the lane has not ticked in 30 minutes, the branches that wait for it (the unit ticks it
once, as it ticks the landing lane). `review_lane.py collect <branch>` clears a hold, through `land_lane.update`: the
tick writes and removes a hold under the same lock, so a hold it replaced at a new head or removed since the unit read it
is left as the tick left it (DESIGN-landing-pipeline.md section 9.3). units/enqueue.md step 2 does nothing else
about reviews; the finishers of every other stop (GATE RED, UNTESTED, a
required check that failed before the queue took the pull request) stay its step 4.

**Measure.** DONE -> review stamp latency per branch (`review_findings.py summary`, `landing_measure.py`);
`review_lane.py status` lists every job of the lane with its log and verdict.

**The worktree lease.** A conflict or findings finisher writes in the branch's worktree, so `launch` takes the worktree's
lease first (`scripts/pipeline/worktree_lease.py`, DESIGN-landing-pipeline.md section 9.1): a `job` lease named by
the run's id, whose heartbeat file the runner touches each poll. Another holder's live lease (an operator's agent, an
implementer, a gate, a landing) starts no finisher and writes no record; the tick says `not started` with the holder. The
run record carries the lease's id, the runner presents it to the agent (WISEOWL_COBOL_LEASE: the finisher's gate and
commits run under it) and releases it when the agent ends. A reviewer is read-only and takes none.

**Tests.** `review_lane.py --self-test` (discovered and run by `scripts/self_tests.py` in every gate and in CI) drives
the tick over planted surveys and stubbed spawn and budget collaborators; the job runner over a stub agent (its deadline,
a loop stop, a job whose exit is its result) is `test_jobs.py`'s, and the replays of the lane's agents as jobs (a dead
finisher resumed at its merge, a dead reviewer resumed then held, two reviews with no verdict held, the adoption of the
run records and the readers over it) are `test_review_lane_jobs.py`'s;
`test_orchestrate_lane.ps1` proves the supervisor names itself and hands the driver the review lane's arguments,
`--max-agents 0` at `-ReviewAgents 0`, and `test_landing_driver.py` that its lane then runs no review step;
`scripts/self_test_arms.py` holds the supervisor's chaining and the enqueue unit's step 2 (its `WIRING`) and the
self-test arms.

### 4.9.2 The landing driver (`landing_driver.py`, kb/Work PB6579)

The owner's rule: each path to main runs sequentially, each step started when the previous ends, never when a
timer or another process next notices. The lanes of 4.9, 4.9.1 and 17.6 are state machines that each advance one step per
tick (the landing lane's tick runs the merge watch, the train lane's `step` and the landings; the review lane's tick starts
the ONE reviewer or finisher of a branch). **One detached driver process per coordination directory** owns their cadence
for every account lane, and nothing else runs them for the loop (the supervisor only ensures the driver, 4.9):
`landing-driver/driver.lock`, an OS lock a dead process releases, makes it one; its cycle runs, for each account lane,
`land` then `review` (no `review` in a lane whose supervisor passed `-ReviewAgents 0`), each step a process of its own
launched as that lane's account (DESIGN-landing-pipeline.md section 9.4), and cycles again after FAST_S (30 s) while a
lane that acts has a path in flight and after IDLE_S (300 s) otherwise. So a gate that ends is released, its train reviewed in the same cycle, its findings answered by a finisher, its
new head gated again (round k+1) and its clean review landed, each within one FAST_S of the step before, never one
supervisor period per step. `test_landing_driver.py` takes a path through those transitions (GREEN -> review in the same
cycle, a reviewer running -> FAST_S, CLEAN -> the next `land` step; FINDINGS and CONFLICT -> their finisher).

**One driver, many paths: the path records.** The decision of PB6579 reads "one driver per path"; the driver is one per
coordination directory instead, because the paths share what serializes them anyway (one gate slot pool, one train
cycle at a time, one `-ReviewAgents` cap) and because each lane already keeps a record PER PATH that names its step and its
head: a train's journal, a landing's attempt, a reviewer's or finisher's job, the survey row of a branch. Per-path
processes would duplicate those records and race on the same locks. `landing_driver.paths` reads them, for one account
lane (its open train and the branches its own survey reads as its own), into one list, a
`PathStep` per path (its branch or `train <id>`, the step that moves it next: `gate`, `land`, `review`, `finish`, `merge
watch` or `build`, its head, and why), each path named once (a train's members are its path). A path is in flight when a
step of it runs outside the driver (a train cycle, a landing attempt, a reviewer or finisher, a queue watch that has not
ended MERGED, LEFT or ALERTED), when the review lane's own rules start its finisher next (`conflict_cause` and
`plan_conflict`, `stop_cause` and `plan_stop`, `plan_findings`: a FINDINGS branch reads DECISION, a CONFLICT or
REFUSAL stop STOPPED, a BOUNCE stop BOUNCED), or when the next cycle can advance it (a branch READY, WAITING FOR REVIEW,
WAITING TO LAND, or BOUNCED with no BOUNCE stop). A branch only the operator can move (STOPPED or BOUNCED with no
finisher due, a watch that has ALERTED, an uncollected review lane hold at its tip) is none: polling it every 30 s would
move nothing. `run.json` names the driver, its pid, the lane and step it is in (written before the step runs), each
lane's mode and, after each cycle, each lane's paths in flight; `landing_driver.py status` prints them. A killed driver
costs one step: the next `ensure` starts a new one, which resumes each path at the step its own lane record names.

**The measure.** Every step's start and end is a line of `landing-driver/steps.jsonl`, written and read by
`landing_measure.py` (`record_step`, `read_steps`, `step_gaps`; the driver imports it, never the reverse, since `land_lane`
imports it too). `landing_measure.py summary` prints the steps recorded and every wait above a minute between two steps of
one lane in one cycle as a DEFECT line (a wait between cycles is the driver's by design); `landing_measure.py gaps`
prints only those.

**Each lane acts or observes (DESIGN-landing-pipeline.md sections 9.2 and 9.4).** `ensure` needs no live supervisor,
and no driver is bound to one: the supervisor calls it every lane period, naming itself (`--supervisor-pid`) so its
settings are recorded for its own lane (the lane its lock names) while it holds the loop lock (`orchestrate.lock`, judged
by `coord.lock_held`, so a reused PID is no supervisor), and the session-start hook (`scripts/hooks/session_start.py`), `autostart.ps1` (10a) and
the host's scheduled task (`install-driver-task.ps1`) call it too, each the main checkout's. Each cycle
reads each lane's mode (`landing_driver.plan_lane`): ACT unless a stop addresses the lane (`land_lane.loop_stop`), its
account's quota is above its line (`budget.py` as that account, at the owner's grant in force for it: section 8 and
DESIGN-landing-pipeline.md section 9.5) or the driver cannot act as its account (`can_act`); otherwise OBSERVE, whose steps are the lane's landing tick
with `--observe <why>` alone: it reaps, surveys, watches the merge queue and journals every bounce (4.9), and starts no
agent, gate, train or landing. A supervisor's exit changes no lane's mode and ends no driver. `run.json` carries each
lane's mode, why and cause.

**The supervisor's git work shares no ref with the driver's ticks.** The `land` step's survey fetches the shared
`refs/remotes/origin/main` at any moment a path is in flight, so the supervisor's adoption (4.10) and its ledger check
(section 14) fetch into refs only they write, `refs/adopt-main/main` and `refs/ledger-state/origin/main`
(`--refmap=`, `--no-write-fetch-head`): two fetches of one ref at once fail one of them "cannot lock ref".
`test_orchestrate_adopt.ps1` case 6 holds that a run which adopts and checks the ledger leaves the shared ref where it was.
Self-test: `scripts/selftests/orchestrator/landing_driver/test_landing_driver.py`.

**The rolling wave hands each path to the driver.** A path starts when an implementer returns READY or
DONE. The wave (`wf_rolling_wave.js`) reviews nothing and answers no findings: for each READY, DONE or DISCHARGED return
(a handed gate that settled GREEN, or a gate finisher's return, included) ONE mechanical `cobol-locator` runs
`landing_driver.py wake --why "w<wave> <letter> <status> <branch>"`, which writes `landing-driver/wake.json`; the driver's
wait re-reads that record every POLL_S and starts its next cycle once it changed after the cycle before began
(`wake_mark`, read before each cycle, so a wake during a cycle leaves no wait after it). A branch returned to an idle
driver is therefore built (READY: the train lane) or reviewed (DONE: the review lane) within 5 s, not after the rest of
an IDLE_S. `wake` starts no driver (`ensure` is the one way a driver starts); with none
running it says so, and the next `ensure` starts one whose first cycle reads the branch. A wake that fails is
logged by the wave and costs only the idle wait. A same-file successor starts once its predecessor's result is in
(no review loop to wait for) and merges that branch; the survey's own rules order the two (`contained`,
`carrying_findings`). The wave returns `staged` (READY, the train's) and `handed` (DONE or DISCHARGED, the review lane's).
`test_rolling_wave.py` runs the wave under node with the real `wake` against a scratch coordination directory, and
`test_landing_driver.py` cases 160 and 170 hold the driver's side. The decision's `Done when` measure is a day of landings with
DONE -> main p90 under 45 minutes (`landing_measure.py summary`).

### 4.10 The loop adopts what landed (`adopt_main.py`)

**Why.** Everything the loop plans from (the register `kb/Work`, DEVLOG, `src/`, the planners, the unit prompts and
the supervisor script) is read from ONE checkout, and every landing is pushed from a worktree, so that checkout would fall one
landing further behind `origin/main` with each merge for as long as the loop ran, and a landed process fix would not
take effect until someone fast-forwarded the checkout and restarted the supervisor by hand. The owner: "fix the loop so it
picks up landed changes itself. We should adopt efficiency improvements as soon as they are available and stable."

**One routine owns it**, `scripts/orchestrator/adopt_main.py adopt`. The supervisor calls it at the top of every iteration,
BETWEEN units (no unit runs, so no tree a unit reads moves under it; a hold that ends loops back through it),
`autostart.ps1` calls it before the supervisor starts, and the landing driver calls it between its cycles while no live
supervisor holds the loop's lock (DESIGN-landing-pipeline.md section 9.4). Two adoptions never run at once: `adopt` holds
the OS lock `<coord>/adopt-main.lock` for its whole decision, and one that finds it held keeps the checkout and names the
holder. It runs beside the
landing driver's ticks (4.9.2), whose survey fetches the checkout's shared ref at any moment a path is in flight, so it
shares no ref with them (the ledger check after each unit, `ledger_state.py owed`, fetches into
its own ref for the same reason). It fetches origin's `main` into
a ref only it writes, `refs/adopt-main/main` (`--refmap=`, `--no-write-fetch-head`), never into the shared
`refs/remotes/origin/main`: every worktree, landing and session fetches into that one, and an adoption whose fetch met
another's would lose with "cannot lock ref" and keep the old commit for a whole unit. It fast-forwards the checkout only when it is:

- **available**: the checkout is on `main`, `origin/main` is strictly ahead of it (never a merge, never a reset; a
  checkout that is ahead or diverged is kept and said so) and no TRACKED file but `.claude/settings.local.json` is modified
  (never a stash; an untracked file is no obstacle); and
- **stable**: CI's push run on main at that commit (`build-and-test.yml`) has SUCCEEDED. A red, pending or unrecorded run,
  a GitHub CLI that is missing or answers badly, keeps the last adopted commit and logs why: an unobserved CI is never a pass.

Each call prints one line (`adopt main: adopted|current|kept <before>..<after> (origin/main <sha>): <reason>`) and records
the adopted commit in `<coord>/adopted-main.json`.

**The supervisor adopts itself.** `SUPERVISOR_FILES` (today `orchestrate.ps1`, the one file the running process holds in
memory; every other loop file is read afresh at each use: the Python tools, `units/*.md`, `handoff.schema.json`,
`steer.ps1`) names what needs a restart. The trigger does not depend on who moved the checkout: the supervisor records the
checkout's HEAD when it loads its script and passes it as `adopt_main.py adopt --loaded=<sha>`, and `supervisor_changed` is
whether `SUPERVISOR_FILES` differ between that commit and the checkout now, in every outcome (adopted, current, kept), so
the attended session's own `git merge --ff-only origin/main` (which `ledger_state.py` asks for when a ledger publish is
owed) restarts the supervisor too. When one differs, the supervisor re-executes
`orchestrate.ps1` from the checkout, still between units: it releases the lock, runs the successor with its own arguments
(`-Unit`, consumed at start, excepted; `-Cluster` as the lanes still running) plus the counters it keeps in memory
(`-CarryFailures`, `-CarryRan`: the circuit breaker and `-MaxUnits` survive),
and exits with the successor's exit code. The successor is handed only the arguments its own param block declares
(read by `Get-Command`, never run): an argument the adopted script declares no parameter for, as when a landing
deletes a parameter the running supervisor holds from its launch, is said (`not carried to the adopted supervisor, which
declares no such parameter: -Name value`) and not carried, because an advanced script refuses an unknown parameter
and never starts, and the lock is already released. A script that declares no parameter takes every argument. The
handoff files, the operator's steer and the unit log are on disk and need no carrying. A landing-lane attempt already
running is detached and finishes on the code it started with; the successor's first tick supervises it. A dry run adopts
nothing. The landing driver follows main the same way with its own files (the modules it has loaded from the checkout)
and hands its lock to a successor on the adopted code
(DESIGN-landing-pipeline.md section 9.4).

**The planners refuse a stale checkout.** The adopted commit is the floor: `plan_wave.py` calls
`adopt_main.require_current` and, when its checkout does not contain the adopted commit, prints both shas and exits 2
(`--allow-stale` plans from it knowingly; no adopted commit recorded, as before any loop has run, passes). The floor is the
adopted commit and not `origin/main`, because a red main is deliberately not adopted.

**Tests.** `test_adopt_main.py` (a scratch repository and its bare origin: adopted, current, red / pending / unrecorded /
unreadable / garbled CI, a green re-run of a red run, the restart trigger, a tracked modification, the settings file, an
untracked file, ahead, diverged, off main, a dry run, the guard, a missing GitHub CLI, `plan_wave.py` refusing, and a
second adoption while the adopter's lock is held) and
`test_orchestrate_adopt.ps1` (the supervisor against a scratch origin and a fake `-GhExe`: a stable landing adopted between
units, a red main kept with the unit still running, a landing that changed the supervisor restarting it with its
arguments, counters and lock, an argument the adopted supervisor declares no parameter for said and not carried, and
a dry run, plus section 8b: the impact-map lane is asked once for an ADOPTED and a
CURRENT commit and never for a KEPT one or a dry run).

## 5. The handoff (`handoff.schema.json`)

Required: `schema_version` (1), `unit` (a unit type, or `operator` for the operator's steer, section 4.8, which also
requires `next_unit` and `next_unit_reason`), `outcome` (`done` · `split` · `failed` · `owner-question`), `summary`
(at most 900 characters; the detail lives in files the handoff points at).
Optional: `next_unit` (one of the unit types, or null to let the deterministic checks choose) with
`next_unit_reason`; `branches_pending` (`{branch, worktree, report, status}`, status one of the rolling wave's
`DONE` · `SPLIT` · `DISCHARGED` · `BLOCKED`); `workflow` (`{run_id, state}` with state `landed` · `stopped` ·
`none`); `landed` (`{commits, gap_before, gap_after, devlog_entry}`); `owner_question` (`{question, context}`), required exactly when `outcome` is `owner-question`;
`notes_touched` (kb/Work ids); `synthesized` (true when the supervisor, not the unit's model, wrote it) and
`checkpoint` (the path of the checkpoint it was built from). Additional properties are refused, so a misspelled key
fails validation instead of being ignored.

### 5.1 Frequent handoffs: the checkpoint, the milestones and the synthesized handoff

A handoff written only when a unit ends is lost with the unit (owner decision: "we need more frequent handoffs written"). Three
mechanisms, in order of how little they trust the model:
1. **`checkpoint.json`, written by the supervisor** (`checkpoint.py write`) at unit start, every `-CheckpointSeconds`
   (default 300), whenever the set of background tasks changes (a Workflow starts, a train lands, a gate ends; at most
   every 10 s) and at the unit's end. It holds the stream counters (calls, context, cost), the running background-task
   count, and every linked worktree's branch, head, commits ahead of `origin/main`, uncommitted-file count (the owner's
   `settings.local.json` and `STATUS.md` excluded) and `STATUS.md` headline, plus the unit's last milestones. No model
   is involved and a failed write never ends the unit. A worktree removed between the listing and its measurement
   (git runs through `git -C`, so the missing directory is an exit 128, not an exception) is left out of the survey and
   the rest is still written; one whose directory exists but whose status git cannot read stays with `uncommitted: null`
   (unknown, never a clean 0), and a failed listing records no worktrees and says so on stderr, since a dead unit's handoff is still synthesized.
  ⛔ The writes during the unit run in the BACKGROUND, one at a
   time (a write due while one runs is skipped), and only the end-of-unit write waits: the worktree probe takes minutes
   on a loaded host, and a synchronous write would stall the event loop (no stdout read, no startup-watchdog tick, no STOP
   check) until a hung unit outlived the watchdog.
2. **`milestones.jsonl`, written by the unit's model** at every milestone (`units/common.md`): one line, `{at, what}`
   plus `shas` or `branches`. It carries what the supervisor cannot see: the decision and its reason.
3. **The synthesized handoff** (`checkpoint.py synthesize`): when a unit ends with no valid handoff (a crash, a kill,
   the background-task ceiling, a malformed file) the supervisor writes one from the last checkpoint, the five last
   milestones and the worktrees AS THEY ARE NOW: `outcome: split`, `next_unit` null, `synthesized: true`,
   `branches_pending` for every worktree that holds work or that git could not measure (`ahead_of_main` or `uncommitted`
   null: an unknown state is never read as clean, and the summary names those branches). The unit still counts as failed for the breaker, and
   `units.jsonl` records `synthesized (<what was wrong>)`. If the SUPERVISOR dies mid-unit (a reboot), `checkpoint.json`
   is still on disk at the next start (a finished unit's checkpoint is moved to `logs\`, never left), and the supervisor
   turns it into the missing handoff before choosing the first unit.
Every unit's checkpoint and milestones are kept beside its log: `logs\<time>-<unit>.checkpoint.json` and
`.milestones.jsonl`.

## 6. The allocator (`alloc.py`)

`python scripts/orchestrator/alloc.py devlog | pb N | code N | wave` prints the allocated value or the range
(`PB<n>-PB<m>`, `COBOL<n>-COBOL<m>`); `peek <kind>` prints the next free value without reserving, with
the truth-source detail. `--coord DIR` (or `COBOL_COORD_DIR`) and `--repo DIR` select the coordination directory
and the repository.

- **One rule per kind, in one place.** The next value is `max(truth, reserved) + 1`, where truth is read from the
  repository on every call:
  - `devlog`: the highest entry number in `DEVLOG/` (`devlog.py`'s reader; one file per entry);
  - `pb`: the highest `kb/Work/PB<n>.md`;
  - `code`: the ceiling of BOTH scans: every whole-word `COBOL\d{4}` in `src/**/*.cs` (outside `bin`/`obj`; the
    parser's series COBOL0001-COBOL0313 shares the prefix and sits below every other code) and every
    quoted `"COBOL\d{4}"` in `src/WiseOwl.Cobol.Editions/Diagnostics/DiagnosticCatalog.cs`. `session_probe.py` calls `alloc.py peek code --probe` and prints that line, so
    the rule exists once;
  - `wave`: the highest wave OR train number in use (`alloc.wave_top`): in a report's name in the reports directory
    (`coord.REPORT_NAME`; a hand dispatch's report included), in the dispatch ledger (`coord.ledger_groups`) or in the
    newest DEVLOG entries' wave and train labels (a train label counts: a wave's first train carries the wave number). `plan_wave.py --wave next` peeks it while it plans and reserves it once the specs check GREEN
    (as it does the codes); a hand dispatch asks `alloc.py wave` before it names its report, so a number handed
    out and not yet written anywhere (the reservation) is never given again.
- **The lock** is `coord.locked(cdir, "alloc.lock")`, the coordination directory's one short mutex: an atomic create (`os.open` with `O_CREAT | O_EXCL`) holding the PID and time.
  A lock older than 60 seconds is stale (the allocator holds it for milliseconds) and is broken by an atomic rename
  to a unique name, so two breakers cannot both win. A waiter retries for 30 seconds, then fails loudly.
- **Reservations** persist in `alloc.json` (`{"devlog": n, "pb": n, "code": n, "wave": n}`), written to a temporary file and
  renamed, so a crash never leaves it half-written. A reservation is never returned: an unused id is a gap, which
  costs nothing, while a reused one costs a renumbering pass.
- Truth wins over a stale reservation file and a reservation wins over a truth that has not caught up (an id handed
  to an implementer whose note has not landed yet). That is exactly the in-flight-worktree case `workstream`
  SKILL §4 names.
- `seed <kind> <value>` raises the reserved mark (never lowers it), for values handed out outside the allocator.

## 7. The closed-rows ratchet (`inventory_ratchet.py`)

`python scripts/orchestrator/inventory_ratchet.py [--base REF] [--head REF|WORKTREE] [--repo DIR]` compares the inventory at
`head` (default the working tree) with `base` (default the merge base of HEAD and `origin/main`, the same default
as `audit_witness_loss.py`, whose `rows_at` it reuses).

- The CLOSED set is the rows whose `state` is `OK`. A row closed at `base` must still be closed at `head`
  (present, state `OK`).
- GAP may not rise: when the GAP count at `head` exceeds the count at `base`, every row that is GAP at `head` and
  was not GAP at `base` (a reopened row or a newly catalogued one) is an offender.
- **The excuse marker**: an offender is excused when a line ADDED between `base` and `head` in a `DEVLOG/` entry or in a
  `kb/Work/*.md` note reads `reopens-rows: <id-or-glob>[, <id-or-glob>...] — <reason>` (an ASCII ` - ` or `: ` is
  accepted in place of the dash; the reason must be non-empty; globs use `fnmatch`, so a catalog harvest can write
  `reopens-rows: SR-10.7.3-* — 10.7.3 harvested`). Only lines added in the range count, so an old note cannot
  excuse a future regression.
- Exit 0 green, 1 with the offending row ids printed, 2 when the inventory does not exist at `base`.

**Wiring:** it is not wired into `enqueue.py checks` (beside `devlog.py check`, before the pull request) or CI's `audits` job
(which would run it with the `changes` job's `BASE`, as it runs `audit_witness_loss.py`). The orchestrator decides when to
turn it on (open decision D5), because it changes the landing contract.

## 8. The budget estimator (`budget.py`)

`python scripts/orchestrator/budget.py [--json] [--now ISO] [--account NAME] [--coord DIR]` and
`python scripts/orchestrator/budget.py --record --weekly W --session S --session-reset ISO` (appends a reading).

- **One account.** Every estimate is one account's (section 2.1): the account `account.py` resolves from
  `CLAUDE_CONFIG_DIR`, or `--account NAME`. Its week starts at ITS weekly reset, the row's `weekly_reset` in
  `model_rules.json` (fixed instants, kept in UTC: account 1 Sunday 10:00 UTC, 03:00 Pacific in daylight saving time and 02:00
  outside it; account 2 Saturday 17:00 UTC, 10:00 and 09:00 Pacific) and its quota is the shared `quota` with the row's overrides. `--record` stamps
  the reading with the account.
- **Anchor.** That account's newest reading: the status line's cached `rate_limits` when measured in the current quota week, at any age (the
  meter shows whole percents, so a figure stands for hours; `budget.live_reading`; a present
  but malformed or future-dated file is reported in the output, `live_problem`; the loop's budget line prints it and the
  anchor's source and age), else `readings.json` (values the owner records with `--record`). Readings
  from before the account's current week's reset anchor nothing; the weekly base is then 0 from the reset. A reading
  with no `account` is ambiguous: it anchors nothing, and the output counts it
  (`unstamped_readings`) so a fresh `--record` replaces it.
- **Spend since the anchor** comes from the local telemetry sink (`usage_report.py`'s `events()` over
  `~/.claude/telemetry/<day>.jsonl`, reused, not re-parsed): every `api_request` after the anchor whose
  `user.account_uuid` is the account's (an event without the attribute is counted: it cannot be attributed, and
  over-counting only holds early; an unknown account id counts every event and says so), converted to weekly points
  per model with `model_rules.json`'s calibration (`tokens_per_point`, counting the token kinds named in
  `counted_token_kinds`).
- **Weekly estimate** = anchor weekly % + points since the anchor, bounded by the meter itself: the
  reading carries `seen_at`, the last time any of the account's status lines still showed that figure for that week.
  Because the meter shows whole percents, the week had not reached the next percent by then, so the estimate is at most
  the figure + 1 + the points spent after `seen_at`. Without the bound, a calibration that over-counts adds up while
  the figure stands for hours and the estimate runs past the meter, stopping work with quota unspent. The budget line says "still shown <age> ago" when the bound applies.
- **Allowance** = (day N + the days of the owner's grant in force for the account) × 14.3 % (day 1 starts at the
  account's weekly reset), capped at the weekly cap (`weekly_cap_pct`, 97 by the owner's instruction, kb/Work R69 §6).
  The plan's line is borrow 0 (kb/Work PB5357: an account above its day line holds until the line passes its
  reading, and spends its remainder by the late evening before its own reset). The owner's grant, recorded with an
  expiry in `<coord>/quota-grants.json` by `landing_driver.py grant`, is the one statement of borrowed days
  (`budget.grant_in_force`; DESIGN-landing-pipeline.md section 9.5): no argument of the supervisor, a unit, the
  planner or a review tool carries any. The output names the grant in force, or the expired newest one, or what is
  wrong with the grants file, and the plan's line beside the allowance in force (`plan_allowance_pct`).
- **The quota in force** is `Account.quota_at(now)`: the shared quota, the account row's `quota` keys, then each of
  the row's `quota_overrides` whose window holds `now` (`from` <= now < `until`). An override is the owner's dated
  special case: it carries the keys it sets and `_source`, the owner's words. `account.py` refuses an entry with no
  source, no quota key, an unknown key or a time without a zone. It lapses by itself at its `until`, so taking it
  back needs no second change. Every reader of the quota asks `quota_at`: the supervisor's budget check, the wave
  planner's headroom (`plan_wave.py --from-budget`) and a unit's own `budget.py` call. So an override lands once
  and governs them all at their next call, with no loop restart and no argument threaded through the prompts. The
  owner's grant reaches them the same way. `-OverrideHold` stays a per-run argument, but neither it nor a grant lifts
  the cap: a `stop-week` ends the loop under both.
- **Session estimate** = the anchor's session % (when its `session_reset` is still in the future) plus points since
  the anchor × `session_pct_per_weekly_pct`; after the reset it starts from 0 at the reset.
- **Decision**: `stop-week` when weekly ≥ the cap; `hold-day` when weekly ≥ the allowance; `hold-session` when the
  session estimate ≥ the soft stop (97 %); else `go`. The hard stop (99 %) is reported as `session_hard_stop_pct`
  (the supervisor does not yet act on it inside a unit; the soft stop before each unit is the guard). `resume_at`
  names when a hold ends.
- Output: `{weekly_est_pct, allowance_pct, plan_allowance_pct, headroom_pct, session_est_pct, decision, resume_at,
  week_start, day, borrow_days, grant, grant_expired, grant_problem, grant_note, account, telemetry_account,
  unstamped_readings, anchor, spend}`.

The estimate drifts from the meter between readings; each status line measurement re-anchors it. A reading refits nothing
automatically: the constants change only by an explicit edit of `model_rules.json` with its date and source (open
decision D6). **The calibration is fitted to telemetry** (input, output and cache-write tokens; cache reads excluded), not to the
subagent tokens the Workflow tool reports, which overcount about four-fold. Opus counts 1.6 M tokens per point, ratios
between families kept, Haiku priced at its own rate instead of the Opus fallback; `session_pct_per_weekly_pct` is 4.0;
the planner's token costs scale with them, so a planned wave costs the same points. `test_budget.py` section 8 pins the
fit to two readings. One interval on one account is a thin fit (the meter shows whole percents): refit whenever two readings
of one account bracket a measured spend (open decisions D6, D8).

## 9. The wave planner (`plan_wave.py`)

`python scripts/orchestrator/plan_wave.py (--budget-points P | --from-budget) [--wave N|next] [--scratch DIR]
[--reports DIR] [--clusters-json FILE] [--half-clusters-json FILE] [--no-branches] [--max-groups N] [--drain] [--dry-run]`.
`--wave` defaults to the allocator's next wave number (`alloc.py wave`, section 6: one past the highest wave in the
reports directory, the dispatch ledger or the newest DEVLOG lines, and past every number handed out; a wave planned with
no report yet, another session's included, holds its number).

The plannable notes are exactly those `fix_clusters.py --json` lists over `clusters.ready_notes_view`, the notes
`work.fixable` admits (a harm flag set and not `process_only`, whatever the `kind`: the predicate `work.py next` uses) that wait on nothing, run twice: once over `status: open`, once over `status: half`.

1. **Awaiting landing.** A note whose newest report is `DONE` and names a branch that is not on `main` yet
   (`prune_worktrees.classify`, reused: `UNLANDED` or `CHECK`) is excluded and listed: re-planning it would dispatch
   work that already exists. The landing and review lanes deal with it first. **Held by a dispatch** (both lanes,
   `held_by_dispatch`): a note a dispatch-ledger group names (a planned or rendered wave, launched
   or not) that no report written since that dispatch names is excluded too, and waits with the group named; it is in
   an agent's hands, or in a planned wave the operator has not launched yet. An
   aborted dispatch is released with `--release`. **A branch's work is one unit**: a finisher
   continues ONE branch, so when an unanswered dispatch holds any note of a SPLIT or FINDINGS report, or of an
   unlanded branch whose commit subjects name several, every other note of that branch waits with the
   holder named (`plan()` after the held loop; the unit is keyed by the BRANCH, so a half note, a report's notes and
   the unreported notes its branch carries hold together; and two DIFFERENT unfinished reports about one branch are
   one group, the newest UNFINISHED report's, never a newer DONE report about another lead). A live agent's LOCK on the branch's worktree holds the unit
   exactly as a dispatch does (`prune_worktrees.locked`, the lock-only half of `owned`, {branch: lock reason}; an operator's HOLD, a
   reason beginning `HELD`, holds it too and is named as a hold with its setter, age and reason, never as an agent,
   `plan_wave.lock_wait`, `prune_worktrees.lock_kind`: hold, agent, dead agent, hand; a hand-started agent leaves no
   ledger entry), while a touch inside `--min-age` alone holds nothing, because it is how a branch reads for three
   hours after its agent has just returned. A branch ANOTHER ACCOUNT owns, or whose owner cannot be read, holds its
   unit too, whatever its state (`prune_worktrees.foreign_rows`, `PlanState.foreign`; each note waits "not this account's
   to finish"): each account plans finishers only for its own branches. An unlanded branch's finisher is one group whatever the cap, as a report's is, so the notes past the cap
   are never planned a second time as clusters beside it; a half note on an unlanded branch is that branch's finisher
   (its half record first), and the unreported notes a report's own branch carries join the report's finisher. A
   note riding on a branch that replays its own (item 2 below: "A replayed branch") is a note of
   the REPLAYING branch's unit: a dispatch holding any note of that branch holds the rider too, and its one finisher
   names the replayed commits once.

   1b. **The file-set partition, for every plan**. With two planners (the loop and an attended or
   Mythos session) a fix-lane group could be planned on a file another session's running group is changing for a
   different note, so every group's files are checked against the
   in-flight set (`inflight_file_sets`: worktrees, unlanded branches, the ledger's still-open groups), each owner read
   ONCE through the branch survey's lifecycle state (`classify_inflight`, `prune_worktrees.live_survey`, the one
   lifecycle rule, MANDATORY-PRACTICES O10, read with the open pull requests exactly as the landing lane reads it, so
   ENQUEUED and BOUNCED mean the same to both): a group meeting FINISHED work (WAITING FOR REVIEW, WAITING TO LAND, ENQUEUED) is
   planned as its CONTINUATION, its `pred` telling it to merge each such branch first (no `after:`: the branch is not
   in this wave); a group HOLDING against RUNNING work (a ledger group with no report yet, a branch IN FLIGHT, STOPPED,
   BOUNCED or undecided as DECISION) waits, the hold and the owner's state named, so an undecided branch is
   decided rather than planned over. RUNNING work HOLDS a group only on a shared MEMBER (`inflight.hold`; the owner decision: "the merge process should handle multiple independent changes to the same file.
   Only if the changes overlap will work be needed"): a shared FILE never holds, nor does a file either side claims whole,
   nor a shared PROSE unit (`source_units.is_prose`: a Markdown section is a whole table or chapter whose rows merge),
   and `make_dispatch_specs.py` refuses the same overlap (a shared note or member) against the dispatch ledger, section 17.
   The same rule governs the groups of ONE wave and the landing check. A group's own work never collides: the branch its `pred` already continues
   (`Group.continues`), a dispatch of its own notes, a branch whose report or commit subjects name its notes (an
   earlier attempt). A ledger group a report answers (its slug) is read through its branch, never its declared set; a
   LANDED branch is gone. No open note reserves a file: a slice holds a group only through the members its work edits. The
   landing check stays the guarantee for R3 work; fix lane against fix lane is never stopped there, and costs at most a
   conflict finisher.
   **The partition meets on MEMBERS, and an unknown or empty set meets nothing** (`inflight.hold`, the
   owner's top priority: "I do not understand why we cannot update separate regions of code in a single
   source file from different groups such that a merge conflict doesn't occur"). A declared set is a `inflight.Claim`:
   its files and, per file, the members it changes there (`scripts/arch/source_units.py`: a C# member, a Python
   function, a Markdown section; a file with none named is claimed whole, which is an UNKNOWN claim on it). Two claims
   MEET by ONE rule, `inflight.hold` (kb/Work PB6985): only where a member of one matches a member of the other on a file
   both claim (a type meets its members, a section its subsections), and never on a Markdown section (prose). A shared
   file, or a file either side claims whole, is no meeting. That one rule decides every question of two pieces of work
   being one: running work holding a note (`inflight.waits`), two groups of the wave joining or overflowing
   (`clusters.member_units`, `plan_wave.plan_partition`), a group continuing a finished branch, and `check_practices.py`
   O2. Sharing a FILE is only a packing preference (item 4). `Claim.__or__` keeps every member either side names, so an
   unknown claim in a group never erases the members its other notes know.
   A note's members come from its site block (`path#Member`,
   `` `path` (`member`, ...) `` with an optional `:line` after the path, the form MANDATORY-PRACTICES R3 and
   `work.SITES_RULE` require, `work.NoteSites.members`), each kept only when the file on the planned tree declares a
   unit every one of them matches (a stale, misspelt or prose name claims the file whole, `work._members_located`, and `work.py check` refuses it for a note held to the site rule, as it refuses a code file named with neither members nor `(whole: why)`, `NoteSites.unnamed` and `undeclared`); an in-flight worktree's or branch's from the units its
   ACTUAL diff touches in each file another claim shares (`inflight.inflight_units`: both sides of every hunk, read
   from one `git diff-tree --stdin -p -U0` and two `git cat-file` batches, plus one `git diff -U0 HEAD` per worktree
   with an uncommitted shared edit, each diff's pathspec bounded by `inflight.bounded_pathspec`: past `PATHSPEC_CHARS` it
   is no pathspec and `shared_hunks` keeps the shared files, so a worktree in the middle of a merge holding thousands
   of changed paths never overruns the command line); a ledger group's from its recorded `members`. An EMPTY set (no note declares a
   site block and no primary file was located, or a dispatch the ledger recorded with no files) meets NOTHING, in
   flight and within the wave: No rule makes an unknown set meet its subsystem (the notes' `area:`): that would reserve a whole
   subsystem for such a note and hold unrelated fixes for hours, and a fix-lane note's folder site reserves
   nothing (`member_index.note_file_set`). The plan table and the group's spec name an empty group `UNPARTITIONED`, and
   the spec asks its implementer to give each note a `**Sites:**` paragraph naming its files and members in its first
   checkpoint; from its first edit its worktree's actual diff is in flight like any other. Every spec, sited or not,
   asks its implementer to add to a note's block each code file or member its diff changes that no block names, in the
   same change (`groups.body_of`), and `work.py check` requires a block of every open note of a
   cluster some note's `tier:` ranks as a campaign, whatever its id (`work.campaign_leads`). A finisher's set includes
   the files and units of the branch it continues (its actual diff). No partition removes
   every conflict (a declared set is a prediction), so the landing's merge conflict, when one still happens, is
   repaired by a conflict finisher (MANDATORY-PRACTICES L12). Every dispatched wave appends its measurement to
   `<coord>/partition-measure.jsonl` (`dispatch_ledger.partition_record`: the same-file pairs run side by side, the notes a
   collision held and why, and WHAT each hold shared as data, `collided_on`, the files and `file#member`s
   `inflight.waits` found, so no reader parses a reason's prose), and `plan_wave.py --partition-summary` prints it per day, beside `landing_measure.py`'s
   bounce causes for the conflicts. The plan_wave cases pin each arm.
2. **Finishers first.** (a) A note whose newest report (by write time, then wave number, `reports.report_order`; header lines only) says `SPLIT` or
   `NOT STARTED`, whatever its branch's state (a `land` unit lands only `DONE` branches, so an unlanded `SPLIT` branch
   held for one was stranded), or says `DONE` with a branch review stamped `Review: FINDINGS` (kb/Work
   PB3027: the landing step never fixes a finding; the finisher's `pred` names the findings file and asks for every
   finding answered by its id) that COVERS the branch tip (`prune_worktrees.stamp_covers`, the branch survey's own
   coverage rule, read through `prune_worktrees.Coverage.review` over the survey's tips: the stamp names the tip, or
   every commit since is mechanical; a stamp at an older head followed by real commits is WAITING FOR REVIEW, a
   diff-only re-review, and the note waits, named, never a group; where the REPORT does not cover the
   tip either (commits after its HEAD that no report describes), the survey reads the branch IN FLIGHT or a DECISION,
   never WAITING FOR REVIEW, and the planner says so from `Coverage.report`, the survey's own `report_since`): one finisher group per predecessor report. A `READY` or `DONE` report whose branch has LANDED is no finisher's,
   whatever notes it calls not started: none of their work is on a branch to continue, so they are the cluster arms', planned
   by their `blocked_by` depth (not as one finisher group, which is never split). STARTED WORK IS THE PLANNER'S WHICHEVER LANE PLANNED IT: the lead
   of a live `FINDINGS` report that the fix lane cannot see (a `process_only` note, or an owner task's note that exists
   only on its own branch, read from that branch: `branch_lead_notes`), and every still-open note a live `SPLIT`,
   `NOT STARTED` or gate-ended report answers whose branch is not on main (a campaign's notes cut short by a fleet stop), is decided by the same
   rule as an open note: its newest report naming it, on any branch, so its review finisher's later report on the
   finisher's own branch (`SPLIT`, `DONE` or `FINDINGS`) supersedes the `FINDINGS` one. The
   branch survey promises exactly this for a covered `FINDINGS` stamp, whatever the report's age (`findings_open`:
   an old report with findings is the finisher's, never "land it"), and its self-test plans the same
   rows with no cluster holding their leads. Every other arm decides such a lead as it decides an
   open note: a dispatch that holds it waits (item 1: its review finisher dispatched and not yet reported is never
   planned twice), the frontier-model hold (item 9) and (c) below all read the planner's leads, never the open notes
   alone. (b) The half
   clusters, one finisher group each. (c) An `UNLANDED` branch whose commit subjects name an open note or a live
   `FINDINGS` lead that no report DECIDES. A newest report decides a note only when an arm above takes it (awaiting
   landing, a finisher, a wait); a newest report on a landed or gone branch decides nothing (`plan_held` drops such a note from
   `newest`), so a live branch whose commit subjects name the note owns it, whoever wrote the report and whether or not it has an
   `account` field, and is never planned over as a fresh cluster; a branch that names one only a report already covers (a `FINDINGS`
   branch its review finisher's newer report superseded) is skipped, not listed for judgment. **A finished report on an unlanded branch holds only the notes its branch carries**: its lead, each
   note its commit subjects name (read as surveyed, before a branch a carrier replays in full loses its own entry) and each note the branch flips to a terminal status; a note its dispatch group listed that none of these
   covers was never started there, so no awaiting, wait or finisher of that report holds it and the cluster arms plan it, as for a landed
   branch. Each finisher's `pred` is a fixed paragraph naming the predecessor report, branch, worktree, head and the
   branch's class (cherry-pick if unlanded, orient from the report if landed). **A carried branch** is the exception:
   when another `DONE` report's branch, not on main, contains it (`branch_carrier`: the fold's carriage over the local
   branches' one ancestry graph, `lane_import.carried_by_ancestry`, DESIGN-pipeline.md 5.4; a same-file successor merged
   its predecessor; two names for one commit carry nothing), its finisher merges that carrier instead of cherry-picking,
   because the commits would otherwise land twice. A carried `FINDINGS` branch still gets its finisher, seen lead or not, unless its carrier's own `CLEAN` review answers
   the findings (the uncapped case, whose findings the successor's review took over: `prune_worktrees.answered_by_carrier`,
   kb/Work the survey's `review_answers` rule): then it waits, naming the carrier, and no second finisher fixes
   them. Otherwise only a
   newer report naming its lead answers its findings, so its `pred` names the carrier (which may land the branch's
   commits first) and merges the `FINDINGS` branch alone. **A replayed branch** is the other way a
   branch's work is carried: the `pred` above tells a `SPLIT` successor to CHERRY-PICK its predecessor,
   so the successor is no descendant of it and `branch_carrier` cannot see it. `branch_replays` reads the commits of every
   unlanded branch beyond `origin/main` by patch id (`git_batch.patch_ids`, two git processes for all of them; the key
   `git cherry` uses for the `LANDED` class, `prune_worktrees.replays`), and a branch is carried when branches that
   OUTRANK it (more distinct patches, then the later report, so no two branches carry each other) hold every one of its
   commits. Such a branch gets no finisher: its notes join the group of the UNCARRIED branch (one with a finisher, never a middle
   link of a successor chain) that replays the most of it (a tie: the later report), or wait while that branch has none. A branch replayed only in part keeps its finisher, whose `pred` names the commits no other
   branch holds. The unlanded-branch arm (c) and the half-note arm read the same rule. A branch a kb/Work note records
   ABANDONED (`prune_worktrees.abandon_records`, the survey's matcher) is never planned from: its reports and notes are
   not read. The branch SURVEY reads the same rule: `replay_view` builds `replays`' inputs for both
   readers, and `prune_worktrees.contained` lists an unfinished (`SPLIT`, `NOT STARTED`) branch that another branch
   replays, or that a branch IN FLIGHT, waiting or `STOPPED` contains, as carried (`IN FLIGHT`, its row naming the
   carrier), never as a `DECISION` row beside the carrier the planner already plans from. The ancestry arm carries every `DECISION` row whatever its report says: a stale `DONE` report, one a later commit outran and one whose lead note already landed describe a branch whose commits land with the carrier. A finisher absorbs every group whose claim shares a member with its own, and by preference one that shares only a file while it has room (item 4).

   **`--drain`** (the owner's drain: "do not schedule new work items but continue all necessary work to
   get in-process work to main") keeps only the finishers of STARTED work: every review-`FINDINGS`
   finisher, a `SPLIT` or `NOT STARTED` report's finisher only while its branch holds unlanded work no carrier holds,
   and (c) on the same terms. No cluster is planned and no finisher absorbs one; a half note's open half, a report whose
   branch landed with work left, and a carried branch's notes wait with the reason, and the clusters' notes are counted.
   Every finisher's `pred` tells it to finish only what its branch started. `--max-groups N` is not a drain: it takes
   the first N groups in rank order, and wave 1075's first was a carried `SPLIT` whose finisher would have started a
   note nobody had started.
3. **Clusters**, minus every note above, ranked by inventory rows claimed (the sum of each note's
   `inventory_rows`, read with `work.py`'s one frontmatter reader), then by harm, each at most the **group size**:
   the notes whose predicted turns one implementer holds (`clusters.notes_cap`: `model_rules.json`
   `wave.turns_per_group` + `wave.turns_per_note` per note, the fit `turns_by_group_size.py` measures, under
   `wave.turn_budget_fraction` of the implementer's turn cap, `coord.agent_turn_cap`). A CAMPAIGN WHOSE GROUPS
   ALWAYS RUN OVER IS SPLIT SMALLER: a `--cluster` wave asks `group_sizes.campaign_cap`, and when the
   campaign's latest 5 FINISHED groups (at least 3; a group still in flight has neither fitted nor shown its pace) were ALL over-size (the progress line's history, section 4.3), the
   group size is the notes its measured pace fits in its limit, `limit // median(minutes per note)`, at least one note
   and never above the turn cap; the plan prints `group size <n> notes: <why>`, the cap reaches `campaign_clusters` and
   the partition, and an overflow's reason names the measurement. One recent group that fitted keeps the turn cap. The
   fix lane always plans at the turn cap.
4. **One step per member; one step per file is a packing preference** (kb/Work PB6985; a shared file is a packing preference, not a partition predicate):
   a later group whose claim shares a MEMBER with an earlier group's (`inflight.hold`, the question the in-flight check
   asks too) is that group's WORK, absorbed into it (`Group.absorb`: its notes, claim, pred and continued branches; a
   finisher's makes it a finisher), and a group meeting several groups of the wave unites them, while the result fits
   the group size. A group sharing only a FILE with placed groups (or claiming a file whole) joins the first of them
   with room within the fix lane's pack cap (`wave.pack_notes_cap`, section 17.3; the campaign lane, which packs no
   groups, joins within its group size), by preference, or runs BESIDE them as a group of its own (owner decision); it never
   waits for them. Past the group size only one sharing a MEMBER is the group's **overflow**
   (`Group.overflow`): its notes wait, named, and the next wave plans them ONTO the branch the group leaves (item 1's
   continuation). `check_practices.py` (O2) refuses two groups of a groups file that edit the same member, with no
   `after:` exception, through `hold`; a shared file alone never refuses a pair. **The absorbed pred states each sentence once** (which
   `check_practices.py`'s once rule, `once_rule.py`, enforces on a rendered spec): a pred is the FACTS that name a branch,
   a note or a report, then the RULES its builder writes the same for every branch, and `Group.absorb` joins preds with
   `join_preds`, which keeps every group's facts in order and states each rule a builder declared with `shared_rule`
   once, at the end. What belongs to the finished group, not to a branch (the CONTINUATION onto the finished branches
   it joined, `Group.join`, and the `--drain` clause), is added once when the group is final (`Group.close_pred`),
   never per group before the join. A new pred builder declares its rule and the drift test in the plan_wave cases
   joins one pred of every kind with every other. Only a DEPENDENCY makes a successor (`after: <letter>`, letter suffixed
   `2`, `3`: section 9.1). **The placement order is the tier** (kb/Work PB3638): groups are placed, lettered and
   chained in tier order, a campaign's effective tier (`work.cluster_order`, passed to `plan` as `tiers`; a finisher
   takes its notes', a group its lowest, lowered by `lift_tiers` to that of every group waiting on it), finishers
   first inside one tier, so the owner's highest tier heads its file's group and its chain. **One chain link per wave** (the owner decision;
   `model_rules.json` `wave.links_per_chain`, 1): a wave runs until its last group returns, so only each dependency
   chain's first link is dispatched, and the later links wait, named, for the next wave, which plans them from the
   branch the earlier link leaves (the partition's continuation, item 1).
   **A one-file chain lands ONCE** (kb/Work PB4396): a group planned onto finished branches records them
   (`continues`), and one with an overflow records its notes (`overflow`), in groups.json and the dispatch ledger
   (`make_dispatch_specs.record`, `dispatch_ledger.record_dispatch`); the branch survey's `chain_links`
   (`prune_worktrees.chain_records` over the ledger) reads a link reviewed CLEAN that a later link carries, or will
   carry, IN FLIGHT instead of WAITING TO LAND, so the landing lane lands only the last link, which carries the rest.
5. **Model per group** from `model_rules.json`: Opus when the primary file or a code site matches a design-heavy
   pattern (`/Oo/`, `.g4`, `Frontend/Grammar/`), a note's area matches (`oo`, `grammar`), or a note's body says a
   design question is open; else Sonnet. A note's examination (item 10) may name `retry_model:`, which raises the
   group's model when it ranks higher in `routing.allowed` (cheapest first): a retry follows a written diagnosis, so the
   diagnosis, never a count of attempts, picks the retry's model. Fable is never a value. The reason is printed per group.
6. **Cost**: tokens per group = `per_group + per_note × notes` for its model, converted to points with
   `tokens_per_point`; each group's landing at `landing_tokens` on Opus (the enqueue unit's turns per branch, kb/Work
   PB3023; seeded at the retired lander's cost over its five-group train). Groups are taken in rank
   order while they fit; a group that does not fit is skipped and a smaller later one may still fit; a successor
   only with its predecessor, and only within `wave.links_per_chain` (item 4); at most `wave.max_groups` (8) groups.
   An overflow whose group the budget or the cap cuts says so in its reason. `per_group_tokens` and `per_note_tokens`
   are seed values (their `cost.source` says why); the group size's turns
   measurement is `turns_by_group_size.py`.
7. **Allocation** through `alloc.py`: three codes per group, reserved only after the wave's specs, rendered on the
   PEEKED codes, check GREEN (item 8). The planner allocates no lead ids (the enqueue unit's clerk takes them when it
   files the landed reports' leads, kb/Work PB3023). No DEVLOG number is planned: an entry is written unnumbered
   (`DEVLOG/pending-<slug>.md`) and numbered when it lands, by `devlog.py stamp`, which takes it from `alloc.py devlog`
   (kb/Work PB3025). `--dry-run` peeks everything and writes nothing: the cluster views, the campaign's view and a member
   index it must regenerate go to a temporary directory the run removes, never into the coordination directory.
8. **Outputs** (not in `--dry-run`). A PLAN THAT DOES NOT END GREEN CHANGES NO SHARED STATE. Before
   it plans, the planner refuses (exit 2) a `--scratch`, `--stop-file` or `--reports` that is not a fleet path
   (`coord.scratch_problem`, `fleet_stop_problem`, `absolute_problem`: absolute on this host, the scratch outside the
   checkout and, from an agent worktree, outside its main checkout too (`coord.main_checkout`, read from the path's
   parts, so a drive-top checkout such as `E:\COBOL` passes), the stop file `STOP-<scope>`; the rules
   `make_dispatch_specs.py` and `check_practices.py` read too), because
   Git Bash makes the drive-relative `E:COBOL-coordscratch` of an unquoted Windows path (three wave units planned into
   a folder inside the main checkout so; the unit prompts single-quote every path). It then writes
   `<scratch>\groups.json` in exactly `make_dispatch_specs.py`'s format (each group also carries its `model` and its
   `file_set`, a list) with the peeked codes and runs `make_dispatch_specs.py --no-record` (the specs and
   `check_practices.py`, nothing recorded). Only on GREEN does it reserve the codes, write `groups.json` again with
   them and run `make_dispatch_specs.py` (the specs, `check_practices.py`, and on GREEN the ledger record of every
   group), then write `<scratch>\wf-args-w<wave>.json` with the rolling wave's args (`scratch, wave, stop_file,
   global_stop, concurrency, authorization, groups`; each group carries its routed `model`, kb/Work PB3868). Exit 1 when the check is red: no code
   reserved, no ledger entry, no args file.
9. **Frontier models wait for the owner.** A note whose work runs on Fable or Mythos says so in its frontmatter,
   `frontier_model: fable | mythos` (the families are `routing.frontier`; `work.py check` refuses any other value),
   and is never planned, in either lane: that approval is per dispatch (MANDATORY-PRACTICES P1) and an unattended
   wave cannot ask, and routing it to Opus would pre-empt the owner's choice. It is printed as waiting, naming the
   model; the attended session asks. The field decides, never the body's prose.
10. **A note that failed is examined before it is retried** (kb/Work PB6983; the owner decision: "one failure should
   be diagnosed before retrying"). A note's FAILED ATTEMPTS (`groups.failed_attempts`) are the reports that name it,
   as the lead or as a rider of the group, over every report (an abandoned branch's included), less those whose work
   is still on its way to main (`going_on`: the branch IN FLIGHT by its own lifecycle, `owned`; its gate running; or
   a finished or READY report on a branch neither landed nor abandoned, which awaits its train, review or landing, so
   a review finisher answering FINDINGS continues the attempt). A SPLIT or gate-ended report stopped short: its
   finisher is a retry. A NOT STARTED report (`progress.answer_orphans`, a dispatch whose runner died before it began)
   attempted nothing and is no attempt (`reports.NEVER_STARTED`). The planner asks only about a
   note still open, so a report whose branch landed counts too: it landed a half and left the rest. When they reach
   `wave.examine_after_failed_attempts` (1) and exceed the attempts the note's newest EXAMINATION answered, the note is
   planned in no arm: `plan_held` decides it over the leads before any arm runs (`examine_wait`), a fresh cluster, a
   half note, a finisher, a rider and an absorbed group alike, and a branch unit carrying it waits whole. An examination
   is a line `examined_attempts: N` at the start of a line in the note or one of its addenda (`clusters.examination`;
   an addendum carries no frontmatter), optionally with `retry_model: <a routing.allowed model>` in the same file;
   the most attempts answered wins. The attended session writes it, as `kb/Work/<id>/<yyyy-mm-dd>-examined.md`, after
   reading the failed reports: the cause, and the bounded remainder for a half landing. The note waits with the reason
   `examine: attempted N time(s) without landing`, and the plan prints an `EXAMINE` line naming every such note. One
   more failure stops it again. A `retry_model` outside `routing.allowed` holds the note, naming the value.

The constants in `model_rules.json` carry their date and source: one weekly point is about 1 M agent tokens on
Sonnet and 0.4 M on Opus (measured over the first waves). The per-group and per-note figures are seeded
from that measurement and refit from `units.jsonl` and `usage_report.py`.

### 9.1 The campaign lane (`--cluster`)

The fix lane plans from harm: `clusters.ready_notes_view` copies into a directory of its own the notes that wait on
nothing and that `work.fixable` admits, a harm flag set and not `process_only` whatever the `kind`
(the predicate `work.py next` ranks by: while `.agent-fleet.json` kept `kind: defect`, a harmed
analysis led `next` and no lane planned it), and `fix_clusters.py` resolves their sites under `src/WiseOwl.Cobol.*`
only (`.agent-fleet.json`). Both halves are derived, never stored, so the public script filters nothing itself. A CAMPAIGN (for example the legacy
retirement or the architecture review) is `process_only` work in `tests/`, `scripts/`, `.github/`,
`docs/` and the legacy tree. A
campaign is a named cluster in the register: every note whose `cluster:` list names the lead (a lead note may list
itself), ordered by the owner's `tier:` and by `blocked_by:`.

- **Selection** is `work.py`'s `cluster_order(items, lead)`, the one reader of `cluster`, `tier` and `blocked_by` (also
  behind `python scripts/spec/work.py next --cluster <lead> [--json]`): every non-terminal note naming the cluster, of
  any kind, whatever its harm flags, with its tier, its depth in the `blocked_by` topology and what it waits on (open
  blockers, in the cluster or not; the open members of a campaign the note is the UMBRELLA of; `status: owner` or
  `blocked`: `work.waiting_on`). A note is READY when it waits on nothing. An umbrella is a lead whose own `cluster:`
  does not name itself (`work.open_led`): its own campaign never plans it, its work is its members, and
  until its last member lands it is no work of the campaign that holds it. A lead that lists itself is a working member of its own campaign and
  is ordered there; a member that the lead blocks, or that the lead's own `cluster:` names (a sibling), never holds it. Whether a note is blocked is DERIVED and never stored: a stored `blocked:` flag would be a second
  spelling of `blocked_by` and go stale both ways, so `work.py check` refuses the key and `waiting_on` is read by
  `next`, `cluster_order`, the ledger, the fix lane's population (`clusters.ready_notes_view`) and the `blocked` view
  (`work.py blocked`). A hold on something that is no note (the owner, a document) is `status: blocked`
  or `owner`, said in the note's body. `check` also holds `blocked_by` to notes that exist and open notes to no cycle.
- **The owner's tier** orders the READY notes: `tier: ["PB3353:1"]`, a list of `CAMPAIGN:N` entries
  (N a positive integer, 1 first), scoped because a note belongs to several campaigns and the owner's order for one
  says nothing about another; `work.py check` refuses an entry that is not `CAMPAIGN:N`, names a campaign twice or
  names one the note's `cluster:` does not. A note with no tier in the campaign ranks after every tiered one. The tier
  read is the EFFECTIVE one, the lowest of the note's own and of every open member it blocks, so tier-then-depth stays a
  `blocked_by` order. It ranks and never releases: a held note stays held. The plan_wave cases (former section 9b) pin the order, the scoping, the lift below, and that a group cap spends its slots on
  tier 1 first however much harm an untiered group carries.
- **Planning** (`plan_wave.py --cluster <lead>`): a note is PLANNABLE when it is ready or when everything it waits on
  is plannable; the rest are printed as waiting with the reason. Plannable notes are clustered on the sites they
  DECLARE (`work.note_sites`, the one reader of a note's structured sites: the paths of its Code site / Site / Sites
  blocks under `model_rules.json` `campaign.src`; never what its prose, a `Gate:` line or a tool command mentions) with `fix_clusters.py`'s own `cluster` (imported, never forked), one topological depth at a time
  so a cluster never mixes a blocker with what it blocks. A note declaring no site file is a group of its own, ordered
  by its chain; when it declares no site block at all its set is empty and it holds nothing (item 1b). `work.py check` (`sites_problems`) refuses an open note filed into any cluster from
  `work.SITES_REQUIRED_FROM` on that has no site block, a `**Sites:**` list or `**Sites:** none (why)`: every
  cluster is a campaign once an operator runs it, so the rule names no campaign. The 198 older notes with none
  stay readable, each an empty set; the open notes of the running campaigns PB3353 and PB3160 were given blocks by hand.
  A site that is a GLOB (`scripts/**/*.py`) is a SWEEP: on a tree (`note_sites(text, repo=...)`) it
  expands with git's `:(glob)` pathspec over the COMMITTED files (`work.expand_globs`: `*` stays in a folder, `**/`
  crosses folders) and claims each file it matches WHOLE, even beside a member of one of them, so a note that rewrites
  seventy scripts holds every group on exactly those files, and the note never lists them by hand (the arm chosen:
  refusing a glob would force a hand list that drifts from what the sweep touches, the shape CLAUDE.md rule 5 refuses).
  A glob and a placeholder (`<P>`, `{A,B}`, `...`) differ: a placeholder declares nothing. The reader never drops
  silently what a held note names: `sites_problems` refuses a note held to a block whose block claims nothing (a path
  outside every campaign root, a glob matching no tracked file) unless it says `**Sites:** none (why)`, and names every
  glob that matches no tracked file. The campaign roots name `.claude/skills`, `.claude/agents` and `.claude/workflows`,
 never `.claude` whole, because `.claude/worktrees` holds whole working copies, and
  `conformance-suite`, whose only code is its harness. A
  group's declared set, the one the partition checks, is its notes' declared sets (files and members) plus its
  primary file, which adds the file and never a member
  (`inflight.collision_set`; DESIGN-architecture-review §8.7), for a fix-lane group too. Clusters never merge for a dependent: blockers that share no member stay their own groups, and a dependent whose
  blockers sit in different groups waits, with its reason, for a later wave (a shared file decides nothing; only a shared member is one change). Ranking puts the tier first
  (a cluster's is its lowest note's, and `clusters.lift_tiers` lowers a blocker's cluster to the tier of every cluster
  that waits on it, so a dependent is never lettered before its blockers' groups), then depth, then rows and harm; a
  fix-lane cluster carries no tier and depth 0, so its rank is unchanged. Everything else is the fix lane's mechanism: awaiting landing, finishers, model
  routing, budget, trains, allocation and outputs.
- **Dependencies become successors, or one group.** A group whose notes wait on notes planned in this wave is
  absorbed into the blocker's group when their claims share a member (`inflight.hold`, kb/Work PB4396: the combination
  answers the blocked_by), and so is one whose blocker rides on a finished branch it continues. A shared FILE never joins a
  step to its blocker's group (a chain of steps over one file is one wave per step). Otherwise it joins
  the TAIL of the blocker group's successor chain (`after:`), so it starts once that chain's tail has returned
  (no review loop to wait for: the landing driver reviews it), merges that tail's branch and builds on it. Nothing in a
  dependency chain is held: its links are other files' steps, and each link reviewed CLEAN lands as it comes, its
  successor's pull request merging on top (owner decision: "Make the changes now and land the clean
  links as they come."). A chain stays linear because a group names one `after:`, so it merges one predecessor's
  branch. In the fix lane there are no links: a claim meeting another placed group's is that group's work (item 4).
  A group whose blockers are planned in no group,
  or still sit in two chains (they did not merge, or the group's own file belongs to another chain), waits for a later
  wave. Its spec says it is a DEPENDENCY
  SUCCESSOR and to return BLOCKED if its blocker did not finish.
- **Standing requirements**. An owner instruction that every group of a campaign must meet and that
  no other change shares (for example keyed-engine cases: process death, refused write or sync, interleaved run units) is
  a bullet of the `## Standing requirements` section of the lead's own note, read by `groups.campaign_requirements`; it is never
  a wave unit's hand edit of `groups.json`. A group is bound by MEMBERSHIP, never by the planning mode
  (`groups.group_requirements`): by every campaign its notes' `cluster:` lists name, so a fix-lane wave that plans a
  campaign member, and a finisher of a campaign branch, carry the requirement exactly as a `--cluster` wave does (the
  campaign that wave runs binds all its groups). The planner writes each requirement, verbatim, into that group's spec
  `body` (under one `OWNER REQUIREMENTS` lead-in per campaign, each requirement numbered; a spec says each rule once,
  so the lead-in is never repeated before every requirement) and its `groups.json` entry (`requirements`: `{campaign
  lead: [requirement]}`); `check_practices.py` refuses a rendered spec that lacks one its own group declares; and the
  branch reviewer (the review lane's, `review_lane.review_prompt`, the only one) is told the group's
  dispatch spec and to check the branch against each of its campaigns' standing requirements, so a branch lacking one is
  a finding (category `requirement`) instead of a CLEAN. A prose section rather than a frontmatter list, because a requirement is a sentence with commas
  and the frontmatter list grammar (`work._split_list`, with its C# parity twin) splits on them. The plan_wave cases
  pin the parse, the body, the practices check and the reviewer prompt, and that a
  real campaign member is bound by that lead's own bullets.
  The owner's SORT and file I/O test sentence is NOT a campaign requirement: its one home is
  MANDATORY-PRACTICES I11, which every rendered implementer spec and finisher brief points at (`check_practices.py`
  refuses a template without the pointer) and which the `review` skill's branch form checks on every diff that reaches
  a SORT, MERGE or file I/O path, campaign member or not. The plan_wave cases refuse a copy of the
  sentence in any lead note's `## Standing requirements`. The binding is the text in every brief and the reviewer's
  reading of the diff, not a computed one. Measured over 356 findings in the branch reviewers' findings
  files: 25 are category `requirement`, and 21 of those name a missing exception-path test on a
  branch that changes a SORT, MERGE or file I/O path; the other four are not an I11 finding on a branch that reaches no
  such path (the planner's own binding, a held-slice bullet of a campaign lead, a code comment and a CONFORMANCE.md row).
  The prose raised no false I11 finding, so a binding computed from a group's file set or its notes' `area` (which
  the register does not normalize) would add a list to maintain and remove nothing.
- **The supervisor** (`orchestrate.ps1 -Cluster <lead>[,<lead>...]`) checks each cluster exists at start, passes
  them to `next_unit.py`, whose campaign rule (section 3.2) alternates `campaign` and fix-lane `wave` units and gives
  the ready leads their campaign turns least recently run first, and ends a lead's lane when every note naming its
  cluster is landed or retired; once no lead is left the loop runs the fix lane alone. A `campaign` unit is a `wave`
  unit whose `plan_wave.py` call carries `--cluster <the lead whose turn it is>` (the `{CLUSTER_ARG}` placeholder).
  Several leads are for INDEPENDENT campaigns: a lead that is itself a note of another lead's cluster (the
  Delete program, is both a lead and a note of the architecture review PB1754) would be planned twice, once as a
  note of the outer campaign and once as its own lane, so the operator passes the outer lead or the inner one, not
  both. Between independent lanes the file-set partition still holds (item 1b, the same rule for every plan): a
  group whose files meet another lane's dispatched, still-open group (`inflight-groups.json`,
  `plan_wave.py#inflight_file_sets`) waits.
- **The handoff names a wave, the supervisor names its lane**. A unit's handoff is written by the
  model from what it sees, so it may name `wave` every time; the campaign rule therefore applies to a handoff's `wave`
  (or `campaign`) as it does to rule 5, and a ready lead that has waited through more than one wave-type unit is logged
  `campaign <lead> ready for N h` at every choice until its turn comes.
- **The fix lane is unchanged** without `--cluster`: the plan_wave cases (former check 8) compare the whole fixture plan with a
  golden that the planner wrote before this lane existed, and `test_orchestrate_campaign.ps1` (8b) compares `next_unit.py`'s
  choice and the wave prompt.

A live campaign run excludes the notes whose
branches await landing, exactly as the fix lane does.

### 9.2 What waits: one rule, one function

A shared FILE never holds work; only a shared MEMBER does. `inflight.waits(claim, running, note)` is the only producer of a
collision wait: the hits (`owner [state]`, `file#member`) of every ACTIVE in-flight owner whose claim shares a member with `claim`,
or None. It is asked of one note's own claim (`clusters.collision_set` of the note's primary file and its declared claim), never of
a group of notes, and every decision about what waits reads the one view of running work, `inflight.landing_view`.

- **A note is decided before any grouping.** `clusters.without_held` removes the notes that wait from the population; a cluster
  that loses notes is rebuilt from the notes it keeps. `member_units` and `pack_by_cost` take only the free notes, so no group
  can carry a waiting note or park a free one. The planner records each parked note with its hits (`waiting`, `collided`).
- **An unknown claim waits for nothing.** A note with no site block claims its primary file whole, and a whole file never
  meets a member (`hold`): git merges what no member says conflicts, and a real conflict at landing is the conflict finisher's.
- **A hold expires with its holder's activity.** An owner is active while it runs: an agent works its branch, a dispatch has no report, another account owns it. A branch the survey reads DECISION (a SPLIT report's, a review
  finding's, an idle one) or BOUNCED (`inflight.IDLE_STATES`), and finished work (a report covers its tip), holds nothing; a group
  that meets finished work continues it.
- **A finisher's unit is one claim.** The branch a finisher continues is one work (its notes are never split), so the unit waits
  on `waits(its claim)`, the claim including the branch's own diff; owners it continues are not holders.
- **The property.** `scripts/selftests/orchestrator/inflight/test_waits.py` draws random claims and running work and checks, against
  an oracle written from the rule: every parked note's own claim meets its holder at a member, no free note is parked, and no group
  packed from the free notes waits.

## 10. What is built and what is not

Built: everything in section 2, with tests. Not built: the separate-process agent pool (section 3.1), the
Task Scheduler entry (4.4), the ratchet's wiring into the lander brief and CI (7), the hook shapes for the WSL
lifecycle commands (4.5), automatic refit of the calibration (8), an in-unit action on the session hard stop (8),
and the terminals mode (13.2). The prototype has never run a real session; the owner's first run is `-DryRun`, then
`-MaxUnits 1 -Unit wave`, then `-MaxUnits 1`.

## 10a. Starting at logon

The reboot path is one Startup entry, `wiseowl-cobol-autoresume.cmd`, written by `scripts/orchestrator/install-autostart.ps1` (run once
by the owner; `-DryRun` shows the file, `-Uninstall` removes it). It opens a Windows Terminal window `cobol-supervisor` in the repo
and runs `scripts/orchestrator/autostart.ps1`, which lives in git: wait 25 s for the desktop, ensure the landing driver
(`landing_driver.py ensure`, before the STOP check: a loop's STOP addresses only its own lane, which the driver then
observes; DESIGN-landing-pipeline.md section 9.4), honour a `STOP` file and a waiting
`OWNER-QUESTIONS.md`, adopt `origin/main` into the checkout (`adopt_main.py`, section 4.10: the routine the supervisor runs between its units), then run
`orchestrate.ps1 -Watch` in that window so the owner can watch it, and print what the exit code means.

This replaced an older arrangement (a script under `%LOCALAPPDATA%` that started an interactive `claude` session whose prompt had
to re-create a session-only cron job at `5 3 * * *`). The supervisor needs no cron: `budget.py` returns `hold-day` until the next pacing day and
`hold-session` until the 5-hour reset, and every unit is a fresh session chained by `handoff.json`, so a reboot loses at most the unit
that was running (a Workflow in flight dies with its process; its worktrees and checkpoints survive, and the
branch survey and the planner pick them up). EXACTLY ONE entry starts the loop: the installer moves every other Startup `.cmd` whose text runs
`orchestrator/autostart.ps1` (an entry written under an earlier name before kb/Work PB3837 retired the product's old names)
to `%LOCALAPPDATA%\WiseOwl.Cobol\replaced\`, and copies there an entry under its own name that does not start the loop before
replacing it: rollback copies, which nothing calls. `test_autostart.ps1` proves the install, that the earlier entry is moved and
an unrelated one stays, the idempotent re-install, the uninstall, that the driver is ensured before the supervisor and under
STOP too, and that STOP and a waiting owner question stop the start, all in temp directories.

The landing driver does not wait for a logon or for this entry: the host starts it. `scripts/orchestrator/install-driver-task.ps1`
(run once by the owner, from an elevated PowerShell) registers the scheduled task `\WiseOwl\COBOL landing driver`, whose
action runs the main checkout's `landing_driver.py ensure` under `pythonw.exe` at startup, at logon and every 5 minutes, with
no execution time limit, a new instance ignored, a missed start run when the host is next available, and no idle, battery or
network condition (DESIGN-landing-pipeline.md section 9.4). `-LogonType` is `Interactive` (the default: no credential stored;
nothing runs until a logon), `S4U` (runs with nobody logged on and stores no password, but without the user's stored secrets,
so each lane observes until a logon) or `Password` (runs with nobody logged on and every secret; Task Scheduler stores the
password). `-WhatIf` prints the task's definition and registers nothing; `-Remove` unregisters it. `test_install_driver_task.ps1`
checks the `-WhatIf` definition of each logon type and the help, with every cmdlet and program that could register, start,
stop or remove a task shadowed by a tripwire. The supervisor's own start stays this Startup entry (D2).

## 10b. Starting an ATTENDED session (and the context-full restart)

The loop is headless and never needs an interactive session, but the owner works with one, and a session cannot start its own
successor: something outside it must launch the new one. `scripts/start-session.ps1` is that launcher, in git, the only one (a
copy in `%LOCALAPPDATA%` would be unversioned and would drift). It starts `claude -n COBOL` in the repository with a prompt that names
no state: the memory index's START HERE note is the single source, so the same script serves a boot start (until the owner installs
section 10a's entry, the Startup `.cmd` calls it) and a context-full restart. There is NO automatic context-full trigger. The attended
session performs the procedure itself, in this order: wind running work down (`stop.ps1`: agents checkpoint, the unit hands off),
save (a resume note marked START HERE, WIP checkpoint commits on the worktree branches), then ask the owner to run the script in a
new terminal. A STOP file left on purpose by that procedure is named in the prompt so the new session clears it deliberately.
`start-session.ps1 -DryRun` prints what would run; `-ConfigDir` starts another account's session (section 2.1).

## 11. Open decisions

- **D1** DECIDED (owner decision): permission mode for unattended units is `bypassPermissions` for the COBOL work; the
  hooks are the guard.
- **D2** Register a Windows Task Scheduler task that starts the supervisor at logon.
- **D3** Build the separate-process agent pool (section 3.1) once measurement justifies it.
- **D9** Install the logon entry (`install-autostart.ps1`) once the supervisor has completed a supervised first run; until then
  the old Startup entry keeps running (owner runs the installer; it changes a Startup file, so I do not).
- **D4** DONE: the WSL lifecycle commands are blocked by `forbidden_commands.py` (its WSL rule, with self-test
  cases); the verdict-chain rule that change also narrowed was deleted by kb/Work PB5234.
- **D5** Wire the ratchet into the lander gate and CI's `audits` job.
- **D6** Refit the token-to-point calibration automatically from consecutive meter readings, or by hand only.
- **D7** The `session_pct_per_weekly_pct` constant (measured 4.0 from one interval of account 2) is a thin fit; more intervals refine it.
- **D8** Which token kinds the calibration counts (section 8): the first meter readings decide whether
  `counted_token_kinds` and `tokens_per_point` match the meter.

## 12. Tests and how CI would run them

Python self-tests in the style of `scripts/hooks/test_dispatch_guard.py` (a script that prints a case count and
exits nonzero on a failure; no framework): `test_alloc.py` (including two real parallel processes allocating
concurrently with no duplicate), `test_inventory_ratchet.py` (a fabricated reopen, a GAP rise, the marker, and the command line end to end in a scratch repository),
`test_budget.py` (with each account's reset, readings and telemetry), `scripts/hooks/test_dispatch_guard.py` (its one rule: a loop
unit's fleet launch refused after `STOP-UNIT`, an attended session's not), `test_adopt_main.py` (section 4.10: the loop adopts a stable main commit, and only that), `test_ledger_state.py` (owed until the current stamp is
marked, owed again after an input-touching commit, not after an unrelated one; per account, the first mark needs `--url`;
a landing pushed from another clone is owed while the checkout is behind, and the mark refuses until it is fast-forwarded),
`account.py --self-test`, `mailbox.py --self-test` (section 15), `test_checkpoint.py` (real linked worktrees: committed, dirty, clean, unreadable; a synthesized handoff checked
against the schema's required and permitted keys), `test_next_unit.py` (no meter unit is chosen, with no reading, an old one, or the history's retired meter lines; rule 4 and the review lane; a handoff naming `enqueue` runs the unit only while rule 4 finds agent work, whatever lane-owned rows the survey holds; rule 2 and the housekeeping through the survey file, kb/Work PB6990; and `enqueue_chains` finds the runs of consecutive enqueue units), `selftests/orchestrator/next_unit/test_triage.py` (the properties of `next_unit.triage` over generated surveys), the plan_wave cases (fixture notes, clusters and reports in a temp directory, rendered through the
real dispatch-spec template and `check_practices.py`'s same-file rule; the fix lane's whole plan against a golden the pre-campaign planner wrote; the campaign lane's selection, `blocked_by` order, `after:` derivation and waits, and `work.py check`'s topology rules, section 9.1), `test_watch_agent.py` (a transcript with a
partial last line), `landing_measure.py --self-test` (the per-pull-request landing record, its completion from GitHub and the summary
against the retired train records, kb/Work PB3028; `landing_rules.py --self-test` keeps the retired train writer out), `landing_check.py
--self-test` (section 4.7's file-set guarantee), the cases of `scripts/selftests/orchestrator/land_lane/` (section 4.9: planted survey rows start
in survey order and only once; a planted exit 3 is a STOP, never retried at its head (the enqueue unit's finisher), an exit 12
(GATE BUSY) only once the worktree's gate lock is free (held until a gate has written its verdict, so a gate still running
owes none; the Linux half left the gate, so the lock is exit 12's only source), and an exit 15 (PREDECESSOR QUEUED) only once no open pull request owns a DEVLOG
entry the branch carries, and a runner is alive only while the process
with its recorded pid is a Python whose command line names its attempt record, so a pid the OS reused never reads
RUNNING; the queue watch on stubbed GitHub facts: queued, merged,
stuck then cleared by the re-run, stuck then cleared by the reopen, the alert, nothing acted on under a stop, a
conflict ends it BOUNCED, a remedy GitHub does not answer is a failed read and the tick still launches; one writer per
field of an attempt record (a concurrent `collect` is kept, a runner's late rc is never overwritten DIED); an exit 5 is
never relaunched at its head and a new head is eligible again; an exit 2 or 9 is retried once; a DIED runner is reaped
and retried once; an exit 8 stops every attempt and names the operator until `clear-halt`; STOP, the hard cap's fleet stop and the
global stop start nothing, and STOP-UNIT alone (the soft cap) does not stop it; the agent work `next_unit.py` reads; a real detached runner records its outcome; on
Windows a spawned runner owns a console with no visible window). The
supervisor's self-test is fifteen parallel parts,
`scripts/orchestrator/test_orchestrate_*.ps1` (adoption and the in-place restart, section 4.10: `test_orchestrate_adopt.ps1`; a finished unit's `handoff.json` archived and not taken for an orphan, and no unit started with `--chrome`, `test_orchestrate_core.ps1`), sharing the harness `testdata/orchestrate_test_lib.ps1`: they drive the
loop with a fake `-ClaudeExe` (`testdata/fake-claude.ps1`) and `open-watchers.ps1` with a fake `wt.exe`
(`testdata/fake-wt.ps1`), and also cover `start-session.ps1 -ConfigDir`, `stop.ps1`, `steer.ps1` (section 4.8: validation,
precedence over a synthesized handoff, a steer written while a unit runs, consumption, an orphan `handoff.json`,
`-Unit`; `test_orchestrate_steer.ps1`), the context policy (section 4.3: the hard cap stops the fleet, the soft cap
does not, and a loop unit's second launch is refused; `test_orchestrate_stop.ps1`) and `account-profile.ps1` (in a
temp HOME). They need PowerShell 7 and are Windows-only (Windows Terminal, `Win32_Process`, `USERPROFILE`, junctions), which
each part declares in its header (`# SELF-TEST-PLATFORM: windows — …`).

**The harness is the one place a supervisor under test is configured, and the one end every part takes.** `Get-OrchArgs`
gives the supervisor's command line and `Invoke-OrchEnv` its environment; `Run-Orch` waits for it, and a case that must
bound a hang (the startup part's big-start case) starts its own process with the same two. Each default holds unless the case
names the parameter: no real landing driver (`-LandLaneSeconds 0`; a driver is a detached process that no supervisor owns and
that runs until something ends it), the scratch repository, no failure backoff, and a `gh` that fails at once first on
`PATH`. Every part ends through `Complete-OrchTest`, which ends any `landing_driver.py` process still running on a
coordination directory under the part's root (a path component named like the root, in whatever spelling the runner's
aliased temp directory gives it) and fails the part with a line naming the case directory and the pid, so a driver a case
starts and leaves is a failed self-test and never a quiet process; a case that asks for a driver ends it itself with
`Stop-OrchDrivers`. `test_orchestrate_harness.ps1` holds it: no part builds a supervisor command line of its own, every part
ends through `Complete-OrchTest`, and a stand-in driver planted by `testdata/fake-part.ps1` is ended and fails its part,
while a driver on a directory outside the root keeps running.

**Every one of them runs in every gate and in CI, found by discovery.** `scripts/self_tests.py` finds
each `test_*.py`/`test_*.ps1` and each script that handles `--self-test` under `scripts/` and runs them all in parallel,
each with a private `COBOL_COORD_DIR`, so none touches the live coordination directory. It is one of the gate driver's
audits (`gate.py` `AUDITS`, before the gate slot), a leg of `linux-gate.sh`, and CI's `linux-self-tests` job
(Linux) and `windows-self-tests` job (Windows, where the Windows-only parts run), each a matrix of shards; a self-test for the other platform is
reported `NOT RUN on <platform>` with its declared reason, never skipped silently. An implementer gate reuses the
recorded PASS of a self-test whose inputs its change left unchanged, so these long parts run there only when a change
touches what they read (DESIGN-test-build-ci.md §3.14.10). The plan_wave fixtures import
`check_practices.py`, so the runner fetches the `tools/claude-skills` submodule when a checkout lacks it.
**The case layout (kb/Work PB3726; section 16.2):** a script's tests live in `<root>/selftests/<path>/<name>/`
(`fixtures.py` and one `test_<world>.py` of `case_<name>(expect)` functions, run by `scripts/selftest_cases.py`), the runner
calls `scripts/selftest_layout.py` before it runs anything, `python scripts/self_tests.py --only <path> ...` runs a case
file by hand, and the plan_wave cases (`scripts/selftests/orchestrator/plan_wave/`) are the first converted subject.
`test_inventory_ratchet.py` runs the command line with `--repo` over planted commits of a scratch repository, never the real one.

## 14. Publishing the ledger after every landing

The owner's rule: "Publish ledger each time." The page is the owner's live view (the artifact recorded in the memory
`conformance-ledger-artifact`), and a stale page is worse than none. Publishing is the one step a headless unit CANNOT do:
its session has no `Artifact` tool (asked on Haiku whether the tool is available, it answers NO), and a
wrapper around the claude.ai API would be a second author of the page. So the work splits where the capability is:
- **A unit renders** (`units/wave.md` step 5, `units/enqueue.md` step 7): `python scripts/spec/gen_ledger.py --out
  {COORD}\ledger.html`; every figure on the page is computed and none is hand-written. The page is per edition (kb/Work
  PB5994): each edition's state is `edition_status.py`'s, the work in flight is `prune_worktrees.live_survey`, the quota
  is `budget.current`. It keeps no series: the GAP trend (`ledger-trend.json`) was removed with the 2023-only view, so a
  render writes nothing but the page.
- **The supervisor announces.** After every unit it runs `ledger_state.py owed`, which compares the page's own stamp (the
  last commit touching an input of the page, `gen_ledger.STAMP_PATHS`, imported so the two cannot disagree) with
  `ledger-published.json`, and prints `LEDGER PUBLISH OWED` in its log when they differ. `stop.ps1 -Status` shows the same.
  The stamp is read on MAIN — `origin/main`, fetched first (`--main-ref`) — never on the checkout's HEAD: every landing is pushed from its own worktree, so the main checkout the supervisor passes as `--repo` stays
  behind until someone fast-forwards it, so a HEAD stamp would read `current` after a landing.
- **The attended session publishes** and records it: `Artifact` publish of the rendered page to the existing URL, then
  `python scripts/orchestrator/ledger_state.py mark-published`. The page is rendered from the checkout, so when the
  checkout's stamp is not main's, `owed` and `gen_ledger.py`'s last line say to fast-forward it first (`git merge
  --ff-only origin/main`) and `mark-published` refuses (exit 2): a page that does not describe main is never marked
  current.
- **Per account** (section 2.1): an artifact belongs to the claude.ai account that published it, and
  another account cannot update it. `ledger-published.json` is therefore `{"accounts": {<name>: {url, stamp,
  published_at}}}`; `owed` compares the running account's stamp; `mark-published --url <url>` records the account's
  artifact the first time (later marks keep it); `ledger_state.py url` and the last line of `gen_ledger.py` name it, or
  say to publish a new one. `gen_ledger.py` writes `<coord>\ledger.html` by default. In an attended session a unit's end arrives as a
  notification, and the publish is the first action after the landing report.
The limit, stated plainly: in a fully unattended run the publish waits for the next attended session, and the log line and
`stop.ps1 -Status` are how it is seen. `next_unit.py` starts no `enqueue` unit for a stale page.

## 13. Watching agents

The owner may want to WATCH agents work, but only at no more cost than running them in the background. So agents
keep running as Workflow subagents, and watching is a separate, read-only view that spends no tokens and can be
started and stopped at will.

### 13.1 The view (built)

- `watch_agent.py <agent-*.jsonl>` follows one subagent transcript (Workflow transcripts live under
  `<config dir>/projects/<repo key>/<session>/subagents/workflows/wf_*/` (the loop's account's config dir, `account.py`
  `project_dir`), each with a sibling `agent-*.meta.json`
  carrying `description` such as `impl-X-<note>` and `model`). Per line: local time, the running count of model
  calls (one per message id), the latest call's context size, and each tool use's name with a 120-character summary
  of its input, or the first 200 characters of assistant text. It reads only complete lines; a partial last line
  waits for its newline, and a missing file waits to appear.
- `watch-agent.ps1 <transcript>` is a tab's entry point: it titles the tab from the meta file, sets UTF-8 output and
  runs the renderer, restarting it if it ever exits abnormally.
- `open-watchers.ps1 -WorkflowDir <dir> | -SessionDir <dir>` opens one tab per agent in ONE named Windows Terminal
  window (`wt.exe -w cobol-agents new-tab --title "<letter> <lead>" --tabColor <Sonnet blue #1E66F5, Opus orange
  #FE640B> pwsh -NoProfile -File watch-agent.ps1 <transcript>`) and keeps scanning, so agents a rolling wave starts
  later get tabs too.
- The supervisor starts `open-watchers.ps1` for a `wave` unit when `-Watch` is passed (the headless session's
  transcripts live under its `--session-id`), stops the scanner when the unit ends (the tabs stay), and never fails a
  unit because a watcher failed.

### 13.2 Terminals mode (optional experiment, not built)

Each agent as its own `claude -p --agent <agent definition> --output-format stream-json --verbose` process in its own
tab (the CLI also has `--agents` and `--include-partial-messages`), so the tab shows the live stream rather than a
transcript view. It is the section 3.1 alternative with a terminal attached, and carries all of that section's costs
(the pool, the successor rule, train assembly, the stall ceiling and the dispatch checks move into the supervisor).
**The measurement that decides it:** run the same group both ways and compare tokens and calls per agent from
`scripts/telemetry/usage_report.py`; adopt it only if it is within 5 % of the background cost. The measured agent
context averages about 340k tokens per call, and startup is under 10 % of an agent's cost, so the difference should
be small, but it is unmeasured. The default stays background.

## 15. The session mailbox (`mailbox.py`)

The owner's rule: the two attended sessions (section 2.1) "pass work to each other without me in the loop unless
needed". `<coord>\mailbox\README.md` is the protocol (kinds, processing, the wake-up watcher, the doorbell); this tool
enforces its message shape, which hand-built JSON gets wrong (a `\b` escape turns a path in `refs` into a
backspace, and unescaped backslashes make invalid JSON).
- `send` writes one whole message atomically into `to-<recipient>\` as `<yyyyMMdd-HHmmss>-<from>-<kind>-<slug>.json`;
  it refuses an unknown kind, a body over 900 characters, empty `refs`, a path ref that does not exist, any control
  character, and a `task` or a Mythos `dispatch` without the owner's approval quote or `--needs-owner`.
  `--unless-pending` sends nothing while the same kind and subject is open.
- `list`, `take` (prints the message; a malformed one is declined into `done\` with the reason, never acted on), `done`
  (adds `result` and MOVES the file, so an inbox is the open set), `watch` (returns when the inbox holds a message:
  the background watcher's body), `session` (reads or updates `operator-session.json` with the account from `account.py`).
- `from` is `mythos`, `operator` or `loop`: after every unit with the ledger publish owed, the supervisor posts one
  `publish` message (per stamp) to the lane of the account running the loop (`send --to account`), pointing at the unit's log (section 14), so the attended session is
  woken by its watcher rather than by reading the supervisor's log.
- It is a transport of pointers, never a work register (CLAUDE.md rule 8).
- **The watcher is visible everywhere a session looks.** The watcher is the only wake-up between the
  lanes, and only the session itself can arm it: it must be that session's own BACKGROUND Bash task, whose exit re-invokes
  the session, so no hook can arm it for them. `status` prints one line: this session's lane (None for a loop unit, which carries
  `COBOL_LOOP_UNIT`; `operator` under the config dir `operator-session.json` names; otherwise `mythos`), its open
  messages (count, oldest, any question, approval, task or needs_owner), and whether a `mailbox.py watch --inbox <lane>`
  process is descended from THIS session's Claude Code process (`coord.process_table`, one kernel snapshot on Windows,
  about 0.1 s; a watcher another session armed wakes that session, so it does not count). With none, the line is a ⛔
  that names the command to arm. The line is printed by `session_probe.py`, which the SessionStart hook runs at every
  start, resume, clear and compaction; by `list`; and by `done` whenever no watcher is armed. A firing `watch` prints
  the re-arm command as it exits.
- **A turn does not end without the watcher.** A watcher exits each time it fires, so a session that
  does not re-arm it goes deaf mid-session, and nothing at session start sees that. The Stop hook
  `scripts/hooks/inbox_guard.py` asks `status` at every attended turn's end and, when it reads false, refuses the stop
  with the ⛔ line as the reason, so the session acts on the inbox and arms the watcher first. A loop unit, a review-lane agent
  (both carry `COBOL_LOOP_UNIT`, section 4.9.1) and a host without the coordination directory pass silently. A turn already continued for a Stop hook (`stop_hook_active`) gets
  the line as a warning instead, so the hook never loops. `watch` fires only on messages NEW TO ITS SESSION: it records the
  ones it returned in `mailbox/delivered-<lane>-<session pid>.json`, keyed by the watching session's Claude Code process
  and pruned to the open messages. So a watcher stays armed beside a message the session has seen and cannot close yet,
  such as one waiting on the owner or a landing still running, and a second session watching the same inbox is still
  woken by every message (one record per inbox would let the first watcher to poll take it from the other). A watch
  deletes the records of sessions whose process has ended. Firing on
  any open message would have made the hook and the watcher loop, one turn per cycle. Such a message, once open past
  `STALE_MINUTES`, is named in a warning at every turn's end, never a refusal. The
  sender sees the other side: `send` warns when the recipient's inbox already holds messages open over 30 minutes
  (`mailbox.stale`), because that peer is probably not watching.

## 16. The pipeline-scripts structure (kb/Work PB3726; owner decision)

**Why.** The owner asked "why do so many changes affect the same scripts?" and decided the structure: tests out of the
scripts, the large scripts split by job, `docs/CONFORMANCE.md` one file per determination. `DESIGN-test-build-ci.md`
§3.14.10 and section 3.17.4 point here and carry nothing of their own.

**Where the cost falls.** The scripts are edited mostly by the operator and Mythos lanes outside the dispatch ledger, so
their cost is the merge conflicts and re-gates of parallel branches, and those meet where the hunks meet: an in-file
self-test, a god class, or a shared data table. `docs/CONFORMANCE.md` is the largest single cost the loop pays on a
file of this structure, nearly all on the whole file; the design docs cost almost nothing, because plain git merges
edits to different sections.

The three rules, each paired with a check so the next case is automatic (CLAUDE.md rule 5):

1. **One job per module.** A module owns one mechanism and the one rule for it; the shared readers (a report, a gate
   record, a landing verdict, an attempt record, the conformance document's sections) live in ONE module each, and every
   caller imports that one. Each script below is a thin CLI over named library modules. The modules this section
   describes form the import DAG §16.10 declares, once, in `scripts/script_layering.py` (`LINES`, `NODES`, `SPLITS`); its
   `--self-test` reads each module's imports from its syntax tree and refuses an edge the DAG does not declare and any cycle.
2. **One case per function, one fixture world per file, no case list in a script.** §16.2.
3. **No wrapper, shim, forwarder, alias or re-export** (CLAUDE.md rule 4). A moved function is imported from its new
   module by every caller in the same landing, and the old name is gone: a split's `git grep` of the old
   `module.member` spellings over `scripts/`, `.claude/`, `tests/`, `conformance-suite/harness/`, `.github/` and `docs/`
   finds nothing outside the DEVLOG and the kb/Work history. Each split's importer list below is the floor, not the sweep:
   the implementer runs `rg -l "import <module>|from <module> import|<module>\." scripts .claude conformance-suite tests
   .github` and moves every hit, because a caller that reaches a name by attribute (`gate.Gate`, `pw.classify`) has no
   import line naming the moved member. A check that reads a script's text for a definition
   (`self_tests.py`'s `entry_point_arms` reads `AUDITS`, `BUILT_SELF_TESTS`, `TOOLING_ONLY` and `SELF_TESTS_REUSE` out of
   `gate.py` by `_module_literal`; its `NET_KNOWN` names six scripts whose self-tests the discovery net must find;
   `landing_rules.py` reads `git_merge.merge(wt, base,` and `conflict_outcome(files)`; `self_test_arms.py`'s `DECLARED`
   and `WIRING` read arm labels and patterns; a code comment's `path#Symbol` that the CITATIONS audit resolves) is
   re-pointed at the module that now holds the text, in the same landing. Such a check fails loudly when its text moves,
   which is why it is named here: the step that moves the text owns the check.

### 16.1 The behavior-neutrality oracle every step uses

A step moves code and changes no behavior. What proves it, per landing, in this order:

- **The subject's own cases pass with the same set of labels.** The implementer lists the labels before (the first
  argument of every `expect(`/`arm(`/`check(`/`ok(` call of the old self-test, by a syntax-tree walk, not a grep) and after
  (the same walk over the case files, plus the `case_` function names), and the review compares the two lists: a label
  that disappeared is a lost case, not a refactor. `self_test_arms.py` holds the labels a design names (§16.2). The
  walk covers every function the old self-test REACHES, not only the subject's own `self_test`: a self-test that
  delegates (`doc_audits.py`'s calls `load(name).self_test()` of each `scripts/docchecks/*.py` module) has its labels in
  the delegates, so the "before" list is the union over the subject and every module whose top-level `self_test*` or
  `*_arms` function it calls. An EMPTY label set is a failure of the oracle, never a match: a subject whose walk finds no
  label (before or after) is examined by hand and the reason written in the report, because two empty sets compare
  equal while every case is lost.
- **Discovery runs the same subjects in the same places.** `python scripts/self_tests.py --list` before and after: every
  subject still found, each file with the same platform (`# SELF-TEST-PLATFORM:`), build need (`# SELF-TEST-NEEDS:`),
  clock declaration (`# SELF-TEST-CLOCK:`) and population declaration (`# SELF-TEST-POPULATION:`) as the self-test it came
  from. A header that does not travel with the cases that need it turns a Windows-only or built-only case into one that
  runs where it cannot, or never runs where it must; this comparison is what catches it.
- **No world is built per case.** The git processes of the subject's run (`GIT_TRACE2_EVENT`) grow by no more than the number of new files.
- **Every caller's own self-test passes unchanged:** `python scripts/self_tests.py` GREEN, which re-runs every self-test
  whose recorded inputs include a module that moved.
- **The loop's own runs**, for a split: one `plan_wave.py --dry-run` of the live coordination directory before and after
  prints the same groups (plan_wave, prune_worktrees), one `prune_worktrees.py` survey prints the same rows
  (prune_worktrees), one `gate.py --await` of a recorded run reads the same verdict and `gate.py --audit-shape` the same
  answer (gate), one `inert_lane.py check` and one `classify` of the last 20 landings' diffs give the same lanes
  (inert_lane), one `enqueue.py land --dry-run` of a WAITING TO LAND branch reaches the same step (enqueue), one
  `land_lane.py status` prints the same lines (land_lane). The implementer pastes both outputs into the report; they are
  the review's oracle for what a self-test cannot see, the live state.
- **The gate**: `pwsh scripts/build-local.ps1 -Priority BelowNormal` GREEN, which includes the CITATIONS audit (every
  `path#Symbol` a comment cites still resolves) and the `script_layering.py` self-test.

### 16.2 Tests out of the scripts: the case layout

**Where a test lives.** The tests of a script `<root>/<path>/<name>.<ext>`, for each live-tools root `live_tools.ROOTS`
(`scripts/`, `.claude/`, `conformance-suite/harness/`), live in the directory `<root>/selftests/<path>/<name>/`:
`scripts/orchestrator/plan_wave.py` → `scripts/selftests/orchestrator/plan_wave/`, `scripts/gate.py` →
`scripts/selftests/gate/`, `conformance-suite/harness/run.py` → `conformance-suite/harness/selftests/run/`,
`scripts/linux-gate.sh` → `scripts/selftests/linux-gate/`. ONE rule, over the roots the runner already lists; no table maps
a test to its subject. A test whose subject is no file under a root (`test_held_analyzer_output.py` holds the BUILD to
succeeding while a process holds the source generator) lives in `<root>/selftests/_tree/<name>/`, the one directory whose
subject the layout rule does not look up.

**What a test directory holds.** `fixtures.py` (the subject's planted worlds: the scratch repository, the planted host,
the fake GitHub, the fabricated notes — built by functions, never at import) and one `test_<world>.py` per FIXTURE WORLD,
each holding one `case_<name>` function per case. A case is one scenario and its expectations: what one `expect(...)`
block of today's self-test asserts about one planted situation. A new case is a new `case_` function; a new world is a new
`test_` file; a new expectation about an existing case is an edit of that case alone. A helper used by one file is a
`_`-prefixed function of that file; one shared by several is in `fixtures.py`. A test double the tests of two subjects
share (`scripts/spec/fake_batches.py`, the fake Message Batches client of `audit_batch` and `transcribe_pdf`;
`scripts/gate_fake_host.py`, `gate.FakeHost` today, which `scripts/arch/perf_baseline.py`'s self-test also plants,
`git grep -n FakeHost -- scripts ':!scripts/gate.py'`) stays an ordinary module beside its subjects: it holds no case
and no expectation, so it is neither a test nor a fixture world, and a tool's own self-test may import it without
reaching into a `selftests/` tree (no module outside `selftests/` imports from one; the layout rule refuses it). The
step that FIRST moves such a double out of its script places it as that module, every user re-pointed in the same
landing, whichever subject converts later.

**Why a world per file and not a case per file.** The worlds are expensive (a scratch repository with a branch in every
lifecycle state, a planted gate host). A file per case would build each world once per case; a file per world builds it
once per file, as today. A case that needs a world of its own builds it in the case, from a function of `fixtures.py`.

**As built: a file may be ONE ORDER-DEPENDENT world.** `scripts/selftests/orchestrator/plan_wave/test_planner.py`
is not a set of independent scenarios: its `case_000` builds the planner's world into module globals (the notes in `WORK`,
`UN`, `DR_*`, `cl`, `gjson`) and the 232 cases after it read and mutate that state in NAME ORDER (the converted self-test
shared one world across hundreds of lines). So in a converted file of that kind the case order is load-bearing, and the
rule "a new case goes where its name sorts" does not hold: a new case there must plant nothing into the shared world
(`fixtures.note()` into the shared `WORK` changes the input of every later case, the golden whole-plan comparison
included), or it builds a world of its own in the case; one that must plant into the shared world is named to sort AFTER
every case that reads it. Splitting the file into independent worlds is the work of the next PB3726 conversion of a
subject of that size (each block's reads of earlier state made explicit in `fixtures.py`); until then the file's
docstring says so and this paragraph is the rule.

**How a test reaches its subject's internals: `selftest_cases.subject(__file__)`.** It derives the subject from the test
file's place by the rule above, puts the subject's directory first on `sys.path` (so the subject's own sibling imports
resolve as they do when it runs), imports it once and returns the module. A test reads and plants internals as attributes
of that module (`gate = selftest_cases.subject(__file__)`; `gate.Gate(fake_host, ...)`, `gate_host._no_slot`); nothing in the
subject is made public for a test, and no test file spells a `sys.path` edit of its own. A subject that is not Python
(`linux-gate.sh`, a `.js` workflow) is run as a process by its cases; `subject` refuses one. The path rule is ONE
function, `selftest_layout.subject_of(rel) -> str | None` (the test file's repository path to its subject's), which
`subject`, the layout rule and the static readers below all call.

**How a case file imports `selftest_cases` with no `sys.path` edit.** `scripts/selftest_cases.py` is one module for
every root (a case file under `.claude/selftests/` or `conformance-suite/harness/selftests/` imports the same one). The
runner starts every file under a `<root>/selftests/` tree with `PYTHONPATH` = `<repo>/scripts` prepended to the
environment's own, built in ONE place (the runner's environment for a case file, beside the encoding and clock
variables it already sets). Python puts the case file's own directory first, so `import fixtures` is the file's own
world and `import selftest_cases` is `scripts/`'s. A hand run goes through the runner too: `python scripts/self_tests.py
--only <path> ...` runs the named discovered files with their headers honoured (the runner's option); a case file
run bare with no `PYTHONPATH` fails at its first import, loudly. The static readers learn the same two facts from the
same functions: `inert_lane._imports` (`source_reads._imports` after section 16.12's split) and `script_layering.py`
resolve `import selftest_cases` in a file under `selftests/` against `scripts/`, and read the call
`selftest_cases.subject(__file__)` as an import EDGE to `subject_of(rel)`. (As built: `inert_lane._imports` takes both
edges, and `script_layering.py` takes none, because it reads only the DECLARED modules' imports and a case file declares
none, so there is nothing of a case file for it to resolve; the layering of the subject's own modules is unchanged.) So
a case file's static import closure holds
its subject and everything the subject imports, as a standalone test's closure does today through its `sys.path`
insert: `inert_lane.import_closure` (the seed of `filter_population.py`'s build-needing self-test and of
`code_readers`) and the layering check keep seeing what the tests reach without a hand CODE_READS entry.

**The fixtures are self-test code to every audit that reads self-test code.** `scratch_repo.py`'s audit (THE AUDIT:
SPAWN, INIT, HELPER) reads a function as self-test scope only when its name says so, a whole
`test_*.py`, or a top-level function only self-test code refers to; a `fixtures.py` is none of these, and its functions
are called from other files. `scratch_repo.self_test_scopes` treats EVERY file under a `<root>/selftests/` tree
as whole self-test scope (the `standalone` reading, by the path, through `selftest_layout`), so a fixture that spawns
`git init` around the scratch-repository helper is refused exactly as it is in a self-test today. A planted case covers
each of the three readings: a `fixtures.py` that runs `git init` directly (the audit RED), a case
file whose closure must include its subject's imports (the closure holds them), and a case file run bare (it fails).

**The collector: `scripts/selftest_cases.py`**, the one runner inside a case file: `run(module) -> int` finds every
`case_*` function of the module, runs them in NAME order (which is also the order the file keeps them in), gives each a
fresh `Expect` (`expect(label, ok, detail="")`, the shape every self-test already uses), prints `PASS`/`FAIL` per label,
counts an exception as a FAIL of that case with its traceback, counts a case that made no expectation as a FAIL (a case
that returns early before its first `expect` passes nothing), refuses a module with no case (exit 1: an empty file is
not a pass), and ends with the
verdict line `=== <file>: PASS|FAIL (n cases, m expectations) ===` and the exit code; `subject(path)` as above. The case's
`expect` is callable as `expect(label, ok, detail)` and has `expect.equal(label, got, want)` for the comparison most
expectations are (the layout rule holds both to the cases). The scratch directories a case makes through
`scratch_repo.scratch_dir` are removed when the process ends, whatever the way out (that function's own `atexit`), so
the collector holds no cleanup list of its own. A test file
ends `if __name__ == "__main__":` with `ensure_utf8()` (the UTF-8 switch every entry point calls first) and
`sys.exit(selftest_cases.run(sys.modules[__name__]))`. No decorator, no registry, no
plug-in. Sorted order makes the insertion point of a new case its name, so two branches that add cases meet only when
their names are adjacent, where an append-point list would conflict every pair.

**How the runner finds them.** `scripts/self_tests.py`'s discovery rule (b) runs a tracked `test_*.py` bare, so a case
file is found the day it is added, and the gate's self-tests, `linux-gate.sh`'s `selftests` leg, CI's `linux-self-tests` and
`windows-self-tests` jobs and the nightly run the runner and name nothing. Reuse traces what each file reads: a
change to the subject or to `fixtures.py` re-runs every file of the subject, a change to one case file re-runs that
file, and the PASS store, the lanes' TOOLING_READS proof and the clock proof apply per file exactly as they apply to a
standalone test today, because each case file IS a standalone test to the runner. A `# SELF-TEST-PLATFORM:`,
`# SELF-TEST-NEEDS:`, `# SELF-TEST-CLOCK:` or `# SELF-TEST-POPULATION:` header applies per file, so a Windows-only world
is one file with the header while the rest of the subject still runs on Linux. (As built: land_lane's real-process world, `test_detached_runner.py`, is a file of its own but carries no header, because the self-test it came from ran on both operating systems, the reused-pid arm reading `/proc` on Linux; a header would have dropped that coverage.)

**The layout rule: `scripts/selftest_layout.py`**, which `self_tests.py` calls on every run before it runs anything, and
whose refusal is the run's RED verdict (`=== SELF-TESTS: RED — layout: … ===`), so no gate, CI job or hand run can run the
self-tests of a tree that breaks it. It refuses, over every live root:
- a directory under `<root>/selftests/` whose subject (the rule above) does not exist, or whose Python subject still handles
  `--self-test` (`self_tests.py_handles_flag`, read from the syntax tree) or defines a `self_test`;
- a file under `<root>/selftests/` that is neither `fixtures.py` nor `test_*.py`;
- a `test_*.py` there that does not end in the `selftest_cases.run` call, defines no `case_` function, keeps its `case_`
  functions out of name order, defines two top-level functions of one name (Python keeps the second silently: two
  branches that each add `case_x` would otherwise lose one with no conflict), defines a top-level function that is neither
  `case_*` nor `_`-prefixed (a `test_x` the collector would never call), or calls `expect(` outside a `case_` function (a
  module-level expectation is a case list again);
- a `fixtures.py` that defines a `case_` function or calls `expect(`;
- a module outside `<root>/selftests/` that imports `selftest_cases` or any module under a `selftests/` tree;
- **THE RATCHET:** the SET of Python files under the live roots and outside `selftests/` that still hold a self-test
  differs from `REMAINING`, the set `selftest_layout.py` declares — a tuple of repository paths, ONE PATH PER LINE in
  sorted order. A file holds a self-test when it handles `--self-test`, is a standalone `test_*.py` the runner runs bare,
  or defines a top-level `self_test*` or `*_arms` function (the eight `scripts/docchecks/*.py` modules, reached only
  through `doc_audits.py`: a delegate is counted, or a conversion that deletes the caller would stop running it with no
  count changing; the rule is the name, so it needs no resolution of who calls it). A path in the tree and not in the set is a NEW in-file self-test, refused
  (write its cases under `selftests/`); a path in the set and not in the tree is a conversion, or a deletion, that did
  not remove its line, refused. Each conversion removes exactly its own subjects' lines in the landing that converts
  them. When the set is empty the last step deletes it and the rule becomes absolute.
  **Why a set and not a count.** The first draft held one exact integer. Two branches that each change the population
  (two conversions, or a conversion and an unrelated branch that deletes a self-tested script or adds a new module with
  its cases) then both edit that one line: git reports a conflict, or, when both wrote the same number, merges clean
  while the count is now wrong, and the second branch's merge group goes red on a count it could not have known. A set keyed one path per line makes
  each branch's edit its OWN lines: two conversions of different subjects merge with plain git, a branch that deletes a
  self-tested script removes its own line, and the rule still refuses both a new in-file self-test and a stale entry.
  This makes the next case automatic (CLAUDE.md rule 5): no step, and no branch outside the campaign, needs to know what
  any other in-flight branch did to the population. Two branches meet only when they remove ADJACENT lines, a
  one-line conflict a finisher resolves by keeping both removals.

**The arms a design names.** `scripts/self_test_arms.py` (`DECLARED`) holds the labels a design requires
of a pipeline self-test, read from the script's source. For a converted subject it reads the subject's test directory
instead and requires each named arm as a `case_<name>` function (a label becomes its case name, lower-cased with every
run of non-identifier characters an underscore); the conversion step rewrites that subject's `DECLARED` entry to the case
names in the same landing. A deleted case still exits 0, which is what the arm check exists to catch.

**The `--self-test` entry points.** Each conversion deletes its subject's `--self-test` handler, its `self_test`
function and every in-file `*_arms`/`Fake*` that only the self-test used, in the same landing (CLAUDE.md rule 4: no
`--self-test` that forwards to the case files survives). Every caller moves with it, and the callers are found by a
sweep that does not assume the script's name and the flag share one literal (a C# test spells them apart:
`Run("--self-test")`, `[InlineData("r2_cost.py", …)]` with `Python(script, "--self-test")`):

    rg -n -e '--self-test' -e 'AssertDeclares' -e 'SelfTestArmSource' -e 'self_test\(' tests scripts .claude docs .github conformance-suite CLAUDE.md

and each hit that names, runs or reads the converted subject is moved in the landing. A skill, brief, design doc, code
comment or C# docstring that says `python <script> --self-test` says `python scripts/self_tests.py --only <case dir>`.
CI and the gates run the runner and name no self-test, so no job changes. **Four compiler tests run or read script
self-tests** (the sweep above): `AnnexA2UndefinedListDriftTests.cs` runs `scripts/spec/extract_annex_a2.py
--self-test`; `ArchReviewFleetDriftTests.cs` runs `--self-test` of `scripts/arch/r2_subsystems.py`,
`r2_inputs.py`, `r2_collect.py`, `r2_cost.py` and `file_census_notes.py` and asserts each verdict string;
`ArchCensusDriftTests.cs` reads the arm labels of `scripts/arch/census.py` and `DerivedVerdictDriftTests.cs`
those of `scripts/spec/derive_verdict_batch.py` through `SelfTestArmSource.AssertDeclares`. The shape is the same for the rest: each subject's required arms move into `self_test_arms.DECLARED` as case names, and the C# run or
read is DELETED in the step that converts the subject — the SELF-TESTS audit runs whenever a change touches a script
(`TOOLING_ONLY`) and `self_test_arms.py` requires the named cases there, so a compiler test that shells
the same Python is a second runner of one test. The step that removes the last caller of `SelfTestArmSource.cs`
deletes it and `SelfTestArmSourceTests.cs`. **The discovery net's known list** (`self_tests.NET_KNOWN`: `gate.py`,
`self_tests.py`, `orchestrator/landing_check.py`, `orchestrator/test_alloc.py`, `hooks/test_forbidden_commands.py`,
`conformance-suite/harness/generate.py`, beside two PowerShell and bash tests) names files whose self-test the net must
find; the step that converts one replaces it in `NET_KNOWN` with one of its case files. The end state of the sweep above, over the whole tree: no hit names a `--self-test` of a Python file. A
**tool whose own name starts with `test_`** (`test_population.py` and `test_leg_report.py`: tools a gate or CI runs,
each with its own `--self-test`, not tests) is renamed out of the `test_` prefix by the step that converts it, every caller moved,
because once it handles no `--self-test` the runner's rule (b) would run it bare as a test. The end state: no
Python file outside `selftests/` handles `--self-test` or is named `test_*.py`; the runner's rule (a) for `.py` files is
deleted, its rule (b) for `.py` files is narrowed to `<root>/selftests/**/test_*.py`, and a `test_*.py` anywhere else is a
layout refusal, never a file that silently stops running. PowerShell and bash self-tests keep the runner's rules as they
are (§16.12).

**The standalone tests.** The 28 `test_*.py` files that are tests, and that already live beside their subjects (`test_alloc.py`,
`test_render_figure.py`, …) are self-tests outside `selftests/` and are members of `REMAINING`; each moves into its
subject's directory as case functions with its directory's batch (§16.10).

### 16.3 `plan_wave.py` → the planner's modules (`scripts/orchestrator/`)

| Module | The job it owns | What it holds (moved from `plan_wave.py` unless marked) |
|---|---|---|
| `reports.py` | THE fleet-report reader: a report file's name, status line, header fields, review stamp, branch and gate run; the one finished predicate and the one order; the notes a report answers | `STATUS_WORD`, `GATE_RUN`, `BRANCH`, `BRANCH_FIELD`, `REVIEW_LINE`, `WORKTREE`, `sha_field`, `HEAD`, `BASE`, `header_sha`, `REVIEW`, `FINISH_STATUSES`, `Review`, `parse_review`, `Report` (with `finished`, `gate_state`), `same_commit`, `header_lines`, `status_line`, `parse_report`, `report_order`, `load_reports`, `ledger_slug`, `answers`, `answered_notes`; and from `prune_worktrees.py` its second copy of the reader: the survey's report record `IndexedReport`, `report_index`, `newest_report` with its matching rule `BRANCH_MENTION`, and `age_minutes` (one reader, one stamp definition) |
| `inflight.py` | What is in flight and whether a claim meets it: worktrees, unlanded branches, the ledger's open groups, the units a diff touches, the local branches as the planner reads them, the meeting rule | `IndexPolicy`, `Claim`, `declared_sets`, `computed_file_set`, `collision_set`, `hold`, `waits`, `InFlight`, `CONTINUED_STATES`, `IDLE_STATES`, `GONE_STATES`, `classify_inflight`, `lands_through`, `landing_view`, `inflight_units`, `split_patch`, `_DIFF_FILE`, `PATHSPEC_CHARS`, `inflight_file_sets`, `work_names`, `changed_files`, `_still_differs`, `_names`, `PB`, `LANDED_CLASSES`, `local_branches`, `git_branch_classifier`, `branch_carrier`, `branch_replays`, `unlanded_branch_notes` |
| `clusters.py` | The plannable population: the notes (main's, a report branch's own, those a branch closes), the fix-lane clusters, the campaign view, tiers, a cluster's claim | `Note`, `note_of`, `load_notes`, `harm_weights`, `branch_lead_notes`, `closed_by_branch`, `add_closed_notes`, `BRANCH_NOTE_FILE`, `ready_notes_view`, `run_fix_clusters`, `declare_fix_lane`, `load_fix_clusters`, `FIX_CLUSTERS`, `campaign_clusters`, `lift_tiers`, `cluster_claim`, `set_claim`, `member_units`, `pack_by_cost`, `without_held` |
| `groups.py` | A group: its shape, letter sequence, model, cost, predecessor instruction, requirements and rendering to `groups.json` | `Group`, `group_of_cluster`, `letters`, `attempts`, `choose_model`, `group_cost`, `landing_cost`, `replay_clause`, `half_clause`, `branch_resume`, `finisher_pred`, `continuation_pred`, `shared_rule` with the rules it declares (`RESUME_RULE`, `UNLANDED_RULE`, `LANDED_RULE`, `HALF_RULE`, `FINDINGS_ANSWER`, `DRAIN_CLAUSE`), `join_preds`, `Group.absorb`, `Group.join`, `Group.close_pred`, `title_of`, `REQUIREMENTS_HEADING`, `campaign_requirements`, `requirements_text`, `group_requirements`, `unpartitioned`, `sites_text`, `body_of`, `as_group_json` (new: the pred join) |
| `once_rule.py` | THE once rule: a spec states each sentence once; the sentence, the test `check_practices.py` holds a rendered spec to, and the repair a joined pred uses (an undeclared sentence stated twice is stated once) | `SENTENCE_MIN`, `sentences`, `repeated_sentences`, `without_repeats` |
| `dispatch_ledger.py` | THE dispatch ledger (`inflight-groups.json`): record, hold, release; the partition measure | `record_dispatch`, `held_by_dispatch`, `release_dispatch`, `PARTITION_MEASURE`, `COLLISION_WAIT`, `partition_record`, `record_partition`, `partition_summary` |
| `plan_wave.py` (stays) | The plan and the CLI | `PlanState` and the stages below, `plan`, `finished_main`, `main`, `MAKE_SPECS` |

Where the built split differs from the table first drafted here, the design follows the code, each for a reason the
import DAG (§16.10) or the code itself gave (CLAUDE.md rule 2):
- `branch_lead_notes`, `closed_by_branch`, `add_closed_notes` and `BRANCH_NOTE_FILE` are `clusters.py`'s, not
  `reports.py`'s or `inflight.py`'s: each reads a note (`note_of`), and the notes are the population's job; a report
  reader or an in-flight module that imported the population would put `clusters` below `inflight`, while a cluster's
  claim (`collision_set`) puts it above.
- `ledger_slug` is `reports.py`'s: `answers`, the one "a dispatch returned" predicate, needs it, and the report reader
  sits below the ledger module. `DISPATCH_LEDGER` and `ledger_groups` were never `plan_wave.py`'s: they are `coord.py`'s
  (the coordination directory's files, beside `REPORT_NAME`) and stay there, since the report reader completes a
  report's notes from the ledger's groups.
- `report_since` stays in `prune_worktrees.py` (for `review_coverage.py`, §16.4): it is the report's coverage of a branch
  tip, read through `unreviewed_since`, the review-coverage rule, which the report reader must not import.
- The survey's `BRANCH_FIELD` is NOT the header's branch field: it matches every name after a `branch` word, a field or
  not, and headers name another branch set under it (chiefly a
  successor's report naming its predecessor's branch). Unifying the two changes which branch the survey credits a
  report to, which is no behavior-neutral move: it is `BRANCH_MENTION` beside `BRANCH_FIELD` in one module, and the
  unification is its own kb/Work note.
- `MAKE_SPECS` stays in `plan_wave.py`: its one reader is the CLI's render step. `work_names` is `inflight.py`'s, the
  changed-file reader's filter. `next_wave` and `RECENT_*` do not exist (the wave number is `alloc.py wave`'s).

`plan()` is decomposed in the same landing into five named stages over one `PlanState` dataclass (its parameters with
their defaults applied, and each derived field written by one stage and read by the later ones), each a function in
`plan_wave.py`: `plan_held` (the leads and each one's newest report: awaiting landing, a finisher to plan, or waiting;
one finisher per branch, the riders on a replaying branch, the dispatch holds, the branch-as-unit holds and the
frontier-model hold), `plan_finishers` (the finisher groups: reports, half notes, unlanded branches), `plan_fill` (the
cluster groups by rows claimed, absorbed into a finisher on their file, then every group in tier order),
`plan_partition` (each group placed against the in-flight work and the groups already placed: held, a continuation, a
successor or a new chain, LETTERED AS IT IS PLACED, since a later group's wait names the letters of the chains it meets)
and `plan_budget` (the placed groups taken while the budget, the group cap and the chain-link cap allow). A new planning
rule is a new stage or a change inside one, never a hunk in a 500-line body. The checks of the plan_wave cases are the
oracle, unchanged (416 `check(` calls, 460 run), with their imports re-pointed in this landing; their conversion to case
files is the next step (§16.10).

Importers re-pointed: `landing_check.py` (`inflight_file_sets`, `changed_files`, `work_names` →
`inflight`; the report reads → `reports`), `progress.py` (→ `reports`, and `agent_evidence`, THE reader of a group's agent transcripts) and `landing_measure.py` (→ `reports`), `review_findings.py`
(the stamp → `reports`), `.claude/skills/workstream/make_dispatch_specs.py` (`record_dispatch` → `dispatch_ledger`;
`Claim`, `computed_file_set`, `IndexPolicy` → `inflight`), `check_practices.py` (`Claim`, `hold` → `inflight`),
`prune_worktrees.py`, `land_lane.py` and `enqueue.py` (report reads → `reports`; the in-flight slugs → `inflight`, the
harm weights → `clusters`), `scripts/spec/ledger_plan.py` (the cost rule → `groups`, the fix lane's clustering →
`clusters`), `scripts/arch/source_units.py` (its self-test arm matches `inflight.hold`), the docstrings and
skills that spelled `plan_wave.<name>`, `GitBatchDriftTests` (the in-flight readers) and `MergeDriverDriftTests` (the
predecessor-merge instructions, now `groups.py`'s), and the §2 component table. `turns_by_group_size.py` read
`coord.REPORT_NAME` already and needed nothing.

**The reports directory's name rules.** The lanes read a file of `coord.reports_dir()` as a fix-lane report
only when `coord.REPORT_NAME` accepts its name, `w<wave><letter>-PB<lead>-report.md`, and they never accept another. A file
that LOOKS like one and that `REPORT_NAME` refuses is not skipped quietly: `coord.REFUSED_REPORT_NAME` (a name starting
`w<digit>` with a `-report` word) is the one rule, read by `reports.refused_reports`, and no other role's file in the directory
(`clerk-...`, `golden-...`, `records-...`) starts so, which a header test ("has a `Branch:` field") or an ending test ("ends
`-report.md`") cannot say. A branch's survey row with no report carries `Row.refused`, the file and the name it needs, and
`evidence` prints it in place of "no fix-lane report names it"; `lane_health.py`, and so the session probe's `lanes  :` lines,
prints one line per such file named by a survey row; `alloc.wave_top` reads `REPORT_NAME` names only, so a refused name holds no wave until it is renamed. `plan_wave
--finished`, `owner.py` and `review_findings.py` take a path and already refuse a wrong name aloud.

### 16.4 `prune_worktrees.py` → the branch survey's modules

| Module | The job it owns | What moves there |
|---|---|---|
| `scripts/orchestrator/branch_classify.py` | The git facts of a branch and of origin: landed by ancestry or by content, the graph, replays, the train records, origin's branches | `absent_from`, `main_names`, `_trains`, `nothing_to_land`, `train_heads`, `train_clusters`, `carried`, `Replay`, `replays`, `replay_view`, `branch_graph`, `classify`, `LANDED_CONTENT`, `Tree`, `worktrees`, `worktree_git_dir`, `uncommitted`, `live_holder`, `LOCK_PID`, `git` (the one runner the fixtures wrap), `ORIGIN_REFS`, `ORIGIN_SKIP`, `ORIGIN_SKIP_PREFIX`, `fetch_origin`, `origin_branches` |
| `scripts/orchestrator/review_coverage.py` | Whether a review covers a branch's head and answers its findings: the mechanical-commit rule, the unreviewed range, the stamp, the findings rule | `DECL`, `METH`, `TEST`, `register_path`, `mechanical`, `unreviewed_since`, `review_holds`, `stamp_covers`, `report_since`, `Coverage`, `findings_open`, `review_answers`, `answered_by_carrier`, `findings_answered_by` |
| `scripts/orchestrator/branch_lifecycle.py` | The lifecycle state machine of one row: the states, the landing state, a one-file chain's links, who acts next | `STATES`, `CARRIER_STATES`, `CARRIED_STATES`, `Row`, `lane_latest`, `at_tip`, `not_queued`, `landing_state`, `stamp_held`, `finisher_due`, `lifecycle`, `evidence`, `note_terminal`, `ChainRecord`, `chain_records`, `chain_links` |
| `scripts/orchestrator/branch_survey.py` | The survey: every branch measured and given its state, the holds between branches, the queue foreseen | `UNREAD`, `survey`, `live_survey`, `survey_json`, `in_flight_slugs`, `contained`, `survey_replays`, `findings_lead`, `carrying_findings`, `carrying_landing_branch`, `owned`, `locked`, `verdict`, `note_rank`, `landing_order`, `foresee_queued` |
| `scripts/prune_worktrees.py` (stays, the CLI) | Printing the survey and pruning: abandon records, remote drops, stale remote refs, `--apply`, `main` | `REPO`, `RECORD_GAP`, `branch_name`, `abandon_record`, `abandon_records`, `drop_remote`, `delete_origin`, `prune_stale_remote_refs`, `apply`, `main` |

Its report reader is `reports.py` (§16.3). The modules sit in `scripts/orchestrator/` because they import
`coord`, `queue_facts` and `reports`; the CLI stays at `scripts/prune_worktrees.py`, where every session, hook and brief
runs it. Importers re-pointed: `plan_wave.py`'s stages (`classify`, `locked`, `owned`, `branch_graph`, `replay_view`),
`inflight.py` (the git facts, through `SPLITS` until now), `land_lane.py` (`live_survey`), `scripts/hooks/session_start.py`,
`devlog.py` (`contained` in its docstring), `git_merge.py` (`mechanical`, `register_path`), `abi_pin.py`,
`review_findings.py` (the findings rule), `git_batch.py`'s docstring, and every case file of plan_wave and land_lane that
plants a survey. The callers most likely missed are the ones that reach a name through `pw.` or `prune_worktrees.`
attribute access rather than an import line: the implementer greps `prune_worktrees\.` over the roots, not only
`from prune_worktrees import`.

### 16.5 `gate.py` → the gate's modules (`scripts/`), in two steps

`gate.py` is the hottest script and holds the hottest class: `Gate`, 944 lines and 43 methods, took 131 of the file's 367
hunks in 14 days. The module-level split alone would leave that class whole, so it is two steps: the module split,
then the class split. The CLI is unchanged in both: `build-local.ps1`, `build-local.sh`,
`wf_rolling_wave.js` (`gate.py --await`), the ONE SHAPE audit (`gate.py --audit-shape`) and `gate.py --rederive` keep
their command lines.

**Step 1, the module split:**

| Module | The job it owns | What moves there |
|---|---|---|
| `gate_verdict.py` | THE verdict vocabulary and its one reader: GREEN, RED, BUSY, HUNG, NOT RUN and its causes, a Reading, what a host's and an audit's verdict line says | `VERDICT`, `BUSY`, `EXIT_BUSY`, `NOT_RUN`, `NotRunCause`, `NOT_RUN_CAUSES`, `UNCLASSIFIED`, `_NOT_RUN_TAG`, `GREEN_VERDICT`, `NOT_RUN_SHOWN`, `Reading`, `not_run`, `read_verdict`, `result_outcomes`, `HOST_PASSED`, `AUDIT_REASON`, `audit_reasons`, `ENVIRONMENT`, `BRANCH`, `GREEN_READING`, `BUSY_READING`, `RED_READING`, `HUNG`, `HUNG_READING`, `Outcome`, `HostRun`, `Ending` (step 2) |
| `gate_runs.py` | THE run store: a run's directory, record, pid, spawn and lock, how a run is named, found, kept and read, the await | `RUN_ROOT`, `RUN_DIR`, `RUNS_LOCK`, `RUNS_LOCK_WAIT_S`, `KEEP_RUNS`, `LOCK_NAME`, `VERDICT_FILE`, `ORIGINAL_VERDICT_FILE`, `PID_FILE`, `SPAWN_FILE`, `START_WINDOW_S`, `RUN_LABEL`, `LOG_FILE`, `AWAIT_PENDING`, `AWAIT_PENDING_EXIT`, `AWAIT_WAIT_S`, `RECORD_SCHEMA`, `SCHEMA_WHOLE`, `SCHEMA_NOTES`, `LANDABLE_SCHEMA`, `LANDING_FIELDS`, `write_pid`, `read_pid`, `write_spawn`, `read_spawn`, `_read_pid_file`, `_RUN_STAMP`, `run_age_s`, `gate_starting`, `read_record`, `record_schema`, `predates_landing`, `_record_exit`, `resolve_run`, `lock_of_run`, `gate_phase`, `gate_running`, `lock_running`, `watch`, `launch_and_follow`, `run_started`, `measuring_runs`, `run_order`, `run_dirs`, `LiveGate`, `live_gate`, `RUNNING`, `STARTING`, `DIED` |
| `gate_audits.py` | THE audits: the list, which lane runs which, what they need first, the CI invariant over them, the ONE SHAPE audit | `AUDITS`, `TOOLING_ONLY`, `CHANGE_SCOPED`, `AUDIT_PREREQUISITES`, `CI_AUDITS_ELSEWHERE`, `CI_PYTHON_RE`, `CI_SUBMODULE_RE`, `ci_audits_not_in_gate`, `SELF_TESTS_REUSE`, `BUILT_SELF_TESTS`, `SHAPE_MODE_RE`, `SHAPE_TREES`, `SHAPE_EXTENSIONS`, `SHAPE_SKIPPED`, `audit_shape`, `audit_shape_main`, `CI_AUDITS_FLOOR`, `CI_AUDITS_SUBMODULE` |
| `gate_host.py` | THE real machine the gate runs on: git, the slot, the audit processes, the build, the listings, the test hosts and their one environment, the bounce results | `FIRST_CLASSES`, `ONLY_CASES`, `CI_BOUNCE_RESULTS`, `GATE_CONFIGURATION`, `BESIDE`, `LOCK_NAME`, `WEIGHTS`, `STACK_TOOL`, `STACK_SAMPLE_S`, `Spawn`, `_no_slot`, `_Live`, `Host` (its test hosts waited on by the hang watchdog: `watched`, `hang_window`, `sample_stacks`), `host_env` |
| `gate_watchdog.py` | THE hang watchdog: a test host's idle window from the committed weights, the idle rule over its tree's CPU and its files, and the naming of the hung test and its code from a `dotnet-stack report` | `HANG_FACTOR`, `IDLE_CPU_FRACTION`, `POLL_S`, `Window`, `window_for`, `Hang`, `Watchdog`, `named_tests`, `stack_modules`, `module_paths` |
| `gate.py` (stays, the driver) | The one gate: `Gate`, its outcome and record, `main` | `Gate`, `print_flush`, `rederive_main`, `main` (and the module's own `REPO`, as every script has; `Outcome` and `Rederived`, `Carry` moved with step 2) |

**As built: the tiers, and four names the table moved.** The four modules are layered `gate_audits` < (`gate_verdict`, `gate_host`) < `gate_runs` < `gate` (`script_layering.py` `LINES`): `gate_verdict.audit_reasons` reads `AUDITS` and `AUDIT_PREREQUISITES`, `gate_host.Host` reads the audits' list and which lane runs which, and `gate_runs.lock_of_run` asks `Host` where a worktree's gate lock is. So `LOCK_NAME` (the lock file's name) and `Spawn` (the type of the slot's spawn function) are `gate_host`'s, not the run store's, which would have made `gate_host` and `gate_runs` import each other; `RUNNING`, `STARTING` and `DIED` (a run's phases) are `gate_runs`'; `ENVIRONMENT`, `BRANCH` and the three Readings are `gate_verdict`'s; `CI_AUDITS_FLOOR` and `CI_AUDITS_SUBMODULE` are `gate_audits`'. `REPO` is each module's own line (`Path(__file__).resolve().parents[1]`, as in twenty scripts), so no module imports the driver. `gate_host` also imports `lane_classification` (to classify a change) and `coord.NEVER_WORK`, two lines the DAG now declares. The trx a test host writes is `gate_host.py`'s, so `test_population.TRX_WRITERS` and the `dotnet test` caller audit name `gate_host.py`.

`AUDITS`, `BUILT_SELF_TESTS`, `TOOLING_ONLY` and `SELF_TESTS_REUSE` move to `gate_audits.py`, so `self_tests.py`'s
`entry_point_arms` (it reads all four out of `gate.py` by `_module_literal`, and its `driver` path names the file), the comment of
`.github/workflows/build-and-test.yml` that says "the SAME list as the gate driver's AUDITS", and `ci_audits_not_in_gate`'s
own message name `gate_audits.py`. `FIRST_CLASSES` and `ONLY_CASES` are the names of the channels to the C# test host:
their VALUES (the environment variable names) are a contract with `tests/_shared/Gate/` and do not change; its
docstrings' `scripts/gate.py FIRST_CLASSES` and `Legs.first` are re-pointed. Importers re-pointed: `enqueue.py`
(`Reading`, `NOT_RUN_CAUSES`, `read_verdict`, `read_record`, `predates_landing`, `RUN_ROOT`, `RECORD_SCHEMA`),
`land_lane.py` (`live_gate`, `lock_of_run`, `gate_phase` → `gate_runs`), `gate_plan.py`, `gate_growth.py`, `capacity.py`'s
docstring, `buildgraph.py`, `inert_lane.py`, `self_tests.py`, `test_population.py` and `test_leg_report.py` (or their
renamed successors), `scripts/arch/perf_baseline.py` (its self-test plants `gate.Gate` over `gate_fake_host.FakeHost`), `scripts/linux-gate.sh`, `orchestrator/progress.py`, `orchestrator/reports.py` (a lazy `import gate` for
`resolve_run`, `watch`, `gate_running` and `read_record` → `gate_runs`),
`orchestrator/queue_facts.py`, `orchestrator/test_rolling_wave.py` (or its case directory), `rendered_views.py`'s and `gen-diagnostics-doc.ps1`'s comments, `wf_rolling_wave.js` (comments only),
`scripts/test_linux_gate.py` (or its case directory), `GateLegDriftTests` (comments), the `gate` skill. `self_test_arms.py`'s
`DECLARED['scripts/gate.py']` already reads case names.

**Step 2, the `Gate` class split.** `Gate` keeps the run and its verdict; three collaborators it holds take the
three mechanisms its methods mix, each a class in its own module constructed by `Gate.__init__` from the host, the run
root, the clock and `say`:

| Module · class | The job it owns | `Gate` methods that become its methods |
|---|---|---|
| `gate_reuse.py` · `PassCarry` | What a recorded run lets this run reuse: the facets of a pass, the carried passes, the passes recorded, a re-derivation | `reusable`, `facets`, `carry`, `record_passes`, `rederive`, `_rederived_keys`, `_listing_at`, `write_rederived`, `red_explained`, with `Rederived` and `Carry` |
| `gate_generated.py` · `Generations` | The generated targets a gate brings up to date, hands to their dependents and checks after them | `_generate`, `_handed`, `_check_generated`, `_all_up_to_date`, `_generated_detail`, and the `_generations` field |
| `gate_legs.py` · `Legs` | The test populations: the plan, the listings, the first classes, the hosts, the population check, the walls and concurrency the record reports | `_plan`, `_pool_listings`, `_listings`, `_first`, `_keep_unreadable`, `_run_hosts`, `_check_populations`, `_assembly_walls`, `_concurrency` |
| `gate.py` · `Gate` (stays) | The run: its stages in order, the audits and lanes, the work beside it, THE one place a verdict is written | `__init__`, `_base`, `run`, `_reused`, `_gate`, `_audits`, `_audits_known_red`, `_audit_red`, `_inert`, `_tooling`, `_tested`, `_verdict`, `_finish`, `_record`, `_record_growth`, `_beside`, `_join_beside`, `new_run`, `previous_run`, `_prune` |

The rule the class split holds: a collaborator returns what it found (a value, or the verdict it reached as a value) and
never calls back into `Gate`; `Gate._finish` stays the ONE place a verdict line and record are written. The moved
methods reach across the new boundaries at seven places (an AST walk of every `self.<attr>` in each moved method), and each is decided:

| Edge today | Decided |
|---|---|
| `_generate` → `Gate._finish` and `Gate._join_beside` (a generated target RED) | `Generations.generate` returns the failure as a value (`GenerationFailed`, the exception's type and text); `Gate._gate` joins the work beside and finishes RED with it |
| `_all_up_to_date` → `Gate._finish` | returns its early verdict as a value; `_gate` finishes with it |
| `_first` → `Gate.previous_run` | `Legs._first` takes the previous run's directory as an argument; `Gate` passes `self.previous_run(run)` |
| `_generate` → `facets` (`PassCarry`) | `Generations.generate` takes the facets as an argument; `Gate` computes them through its `PassCarry` |
| `record_passes` → `_generations` (`Generations`' field) | `PassCarry.record_passes` takes the generations' outputs as an argument (`Generations.outputs()`); `PassCarry` never reads `Generations` |
| `_pool_listings`, `_run_hosts` → `_handed` (`Generations`) | `Legs` is constructed with the `Generations` instance and calls its `handed`: a downward edge, so `gate_legs` sits above `gate_generated` |

**As built.** The collaborators are `Gate.passes` (`PassCarry`), `Gate.generations` (`Generations`) and `Gate.legs` (`Legs`), and their methods lose the leading underscore (a collaborator's own API: `PassCarry.reusable`, `.carry`, `.record_passes`, `.rederive`, `.write_rederived`; `Generations.generate`, `.handed`, `.check_generated`, `.all_up_to_date`, `.detail`, `.outputs`; `Legs.plan`, `.pool_listings`, `.listings`, `.first`, `.run_hosts`, `.check_populations`, `.assembly_walls`, `.concurrency`). Four things the table did not say. (1) `Outcome` and `HostRun` are `gate_verdict`'s: every collaborator fills fields of the outcome it is handed (`out.keys`, `out.first`, `out.populations`), so the record's shape sits below all three, with the verdict vocabulary it is made of. (2) A collaborator that reaches its own end returns a verdict as a value: `Ending(verdict, detail, code)`, a `NamedTuple` of `gate_verdict`, which `Gate._finish` writes (`Generations.all_up_to_date`); a generated target that failed returns `GenerationFailed(kind, text)`, which `Gate._gate` joins the work beside and finishes RED with. (3) `Legs.first` takes the previous run's directory (`Gate.previous_run`, which stays: it reads the run store) as its argument, `PassCarry.record_passes` takes `Generations.outputs()`, `Generations.generate` takes the facets (`PassCarry.facets`), and `Legs` is constructed with the `Generations` it hands the hosts: the seven edges decided above, and no eighth. (4) The tier line is `gate_audits` < (`gate_verdict`, `gate_host`) < `gate_runs` < (`gate_reuse`, `gate_generated`) < `gate_legs` < `gate`.

So `gate_reuse` and `gate_generated` are one tier whose modules never import each other, `gate_legs` the tier above
them, and `Gate` above all three; `script_layering.py` declares that line (section 16.10 of this document) and refuses
any other edge. A moved method whose walk finds a `self.<attr>` this table does not decide is a design change, recorded
here in the same landing (CLAUDE.md rule 2).

### 16.6 `enqueue.py` → the landing step's modules (`scripts/orchestrator/`)

| Module | The job it owns | What moves there |
|---|---|---|
| `landing_verdict.py` | THE vocabulary the landing writes and the lane reads: the exit codes, the verdict line and its one-line rule, the ENQUEUED line and its parser, the remedies | `EXIT_CONFLICT`, `EXIT_MERGE_INCOMPLETE`, `EXIT_QUEUE_NOT_ACTIVE`, `EXIT_GITHUB`, `EXIT_UNREVIEWED`, `EXIT_GATE_BUSY`, `EXIT_LAND_BUSY`, `EXIT_UNTESTED`, `EXIT_PREDECESSOR_QUEUED`, `EXIT_STORE_UNPUBLISHED`, `QUEUED`, `QUEUED_LINE`, `REMEDY_GATE_TIP`, `REMEDY_OLD_GATE`, `REMEDY_LINUX`, `REMEDY_LINUX_RED`, `UNREVIEWED_LANES`, `CATCH_UP`, `one_line` |
| `land_checks.py` | The landing checks (`enqueue.py checks`): one check, the table, the range run, the re-run | `Check`, `CHECKS`, `run_checks`, `rerun_check`, `_script_runner` |
| `land_tree.py` | The worktree a landing acts in: its state, dirty paths, main fetched and merged in with plain git | `worktree_of`, `WorktreeState`, `worktree_state`, `dirty_paths`, `fetch_main`, `merge_main`, `_git` |
| `land_evidence.py` | Whether the tip is tested and its passes published: the gate lock, the recorded gate, the recorded Linux run of a change that touches a script, the pass store's ref (kb/Work PB5235) | `Publish`, `Tested`, `gate_busy`, `tested_locally`, `linux_tested`, `publish_passes` |
| `land_queue.py` | GitHub's side of a landing: the queue state, the open pull requests, open or queue the pull request, requeue, its text, the predecessors, the record of a block, the review gate, the landing measure | `Gh`, `Measure`, `queue_state`, `open_pull_requests`, `queue`, `requeue`, `pull_request_text`, `PR_LIST_FIELDS`, `FILES_LISTED`, `open_predecessors`, `awaited_predecessors`, `record_blocked`, `review_gate`, `measure_landing` |
| `enqueue.py` (stays, the step) | `land` in its numbered steps, `_stamp`, `main` | `land`, `_stamp`, `main`, `HERE` |

`Say` (`Callable[[str], None]`), today written four times (`enqueue.py`, `land_lane.py`, `review_lane.py`,
`landing_measure.py`), is `coord.py`'s once, and all four and every new module import it. `landing_rules.py` reads
`git_merge.merge(wt, base,` from `land_tree.py` and `conflict_outcome(files)` from `enqueue.py`
after this. Importers re-pointed: `land_lane.py` (the `EXIT_*` imports and the verdict line → `landing_verdict`;
`rerun_check`, `requeue` → `land_checks`, `land_queue`; `tested_locally`, `open_predecessors` → `land_evidence`,
`land_queue`; `worktree_state`, `queue_state`, `merge_main`, `QUEUED_LINE` by owner), `review_lane.py`, `next_unit.py`,
`capacity.py`'s and `detached.py`'s docstrings, `scripts/hooks/forbidden_commands.py` (`enqueue.py land` is still the
command), `.claude/skills/workstream/references/landing.md` and `units/enqueue.md` (names only).

### 16.7 `land_lane.py` → the landing lane's modules (`scripts/orchestrator/`)

| Module | The job it owns | What moves there |
|---|---|---|
| `lane_state.py` | THE lane's state files under `<coord>/land-lane/`: attempt records (one writer per field), the re-arms, HALT, the tick lock, the survey copy (the lane directory's and HALT's names are `coord.LAND_LANE_DIR` and `coord.LAND_HALT`) | `ATTEMPTS`, `SURVEY`, `REARM`, `TICK_LOCK`, `EXIT_STATE`, `Git`, `lane_dir`, `now_utc`, `slug`, `ATTEMPT_NUMBER`, `attempt_order`, `attempts`, `by_branch`, `update`, `finished`, `classify`, `trailing`, `effective`, `last_verdict`, `queued_pr`, `rearm_path`, `rearms`, `drop_stale_rearms`, `rearm`, `rearm_hold`, `rearm_effect`, `stop_reason`, `loop_stop` |
| `conflict_brief.py` | The conflict brief a finisher starts from | `CONFLICTS`, `NOTE_ID`, `MAIN`, `BRIEF_NOTES`, `_note_line`, `conflict_brief`, `brief_path`, `main_of`, `write_conflict_brief`, `show_conflict_brief` |
| `lane_bounce.py` | THE class of a merge-queue red (the `gate` skill's THE RULE): its facts, the one pure decision, the watch's step on a classified bounce | `REQUEUE_BOUNCE`, `CLASSIFY`, `NAMED`, `RedFacts`, `classify_red`, `red_facts`, `bounce_step`, `classify_bounce` |
| `lane_decide.py` | What the lane does with one branch: the decision from its attempts, the waits, the candidates | `WAITS`, `RETRYABLE`, `QUEUE_OWNED`, `SURVEY_MAX_AGE_MIN`, `Decision`, `decide`, `tip_of`, `runner_alive`, `survey_rows`, `row_dicts`, `gate_lock_free`, `land_lock_free`, `lock_free`, `predecessor_free`, `wait_free`, `candidates` |
| `lane_watch.py` | The queue watch of a queued pull request and its remedies | `QUEUE_GRACE_MIN`, `WATCH_DONE`, `WatchStep`, `_iso`, `watch_step`, `WatchEffects`, `real_effects`, `watch_text`, `watch_queue`, `notify_account` |
| `lane_status.py` | The read side: the view `next_unit.py` and the probe print, the agent work, status lines | `ACTION`, `Lane`, `view`, `AgentWork`, `BounceStop`, `bounce_stop`, `agent_work`, `outcome`, `brief_text`, `status_lines`, `collect` |
| `land_lane.py` (stays, the lane) | The tick: survey, decide, launch, reap; the runner; `main` | `HERE`, `tick`, `launch`, `reap`, `run_attempt`, `LaneError`, `main` |

Importers re-pointed: `next_unit.py` and `orchestrate.ps1`'s `land_lane.py status`/`tick`/`rearm` calls (the CLI is
unchanged), `session_probe.py` and `enqueue.py` (`view` → `lane_status`), `progress.py`, `self_test_arms.py`'s
`DECLARED` and `WIRING` entries for the lane (case names; the supervisor's `'land_lane.py'` start it reads is
unchanged), `landing_rules.py` (`merge_conflicts(`, `outcome_files(` → `conflict_brief.py`), and `review_lane.py`
(section 4.9.1), which uses `update`, `attempt_order`, `attempts`, `by_branch`, `view`, `finished`, `bounce_stop`, `loop_stop`,
`runner_alive`, `tip_of`, `notify_account`, `show_conflict_brief` and the survey's rows: each import is re-pointed to its
new module, and `review_lane.py` is declared in `scripts/script_layering.py` beside them.

### 16.8 `docs/CONFORMANCE.md`: one file per entry, one reader, a rendered whole

**The source** is one large file, whose shape is less regular than its headings suggest
(`grep -n "^## \|^### " docs/CONFORMANCE.md`; the counts by `awk 'NR>=119&&NR<2983' docs/CONFORMANCE.md | grep -c
'^- \*\*'`, then the same with `D-` added):
- section 1 the summary, then section 2 the A.3 table and one line after it;
- section 3 the determinations: 125 top-level `- **…**` bullets before section 3.1, of which 75 open with a `D-<KEY>` and
  50 carry no key (`- **I-O status '0x' case equivalence** (E.2 item 17)`, `- **Transfer of control includes sections
  …**`); then the numbered subsections 3.1 (the A.2 undefined cases) and 3.2 (the extensions table), and 3.3 to 3.10
  with a 3.7.1 between 3.7 and 3.8 (the COBOL-85 determinations);
- section 4 the four documented-non-support facilities, then about 720 lines AFTER them ("Beyond these four whole
  facilities…", INHERITS, "The locale facility … CLAIMED WHOLE");
- section 5 the A.4 table and one line after it; section 6 maintenance;
- section 7 the A.1 register (`DOC-A.1-<item>` rows), then 70 lines after its table ("A.1 item 56 - the numeric DISPLAY
  survey"); section 8 the derivations (`DRV-<rule-id>` rows).

It took 123 of 792 landings and 161 dispatch holds in 14 days (§16), 137 of the holds on the whole file. No compiler
test reads it (every Markdown file is inert); the tests read the extract
`tests/version-matrix/conformance-register.json`, which `doc_audits.py --write-register` writes from it.

**Its readers today** (`rg -n 'CONFORMANCE' -g '*.py' scripts conformance-suite/harness`, the ones that open the file or
plant its reader): `scripts/spec/inventory_schema.py` (`REGISTER_PATH`, `register_cells`, `register_section`,
`register_section_at`, `register_determinations`: THE parser of sections 7 and 8), `scripts/docchecks/common.py`
(`CONFORMANCE`, the path every docchecks module reads through `common.text`), `scripts/docchecks/register.py` (sections
2, 5, 7, 8, the extract), `scripts/docchecks/facts.py` (section 3.2, D-RW1, section 4, the section 7 rows),
`scripts/docchecks/inventory.py` (the `#anchor`s of inventory rows), `scripts/docchecks/design.py` (`user_documents` and
`_boolean` read the whole through `common.CONFORMANCE`), `scripts/spec/audit_annex_a1.py` (section 7),
`scripts/spec/audit_derivations.py` (none: it reads section 8 through the registers' extract, never the Markdown), `scripts/spec/gen_ledger.py` (sections 2,
4 and 5, posture by heading number), `scripts/differential_fuzz.py` (the section 5 table), `scripts/spec/phase_b_batch.py`
(whole-text search for dossiers), `scripts/spec/inventory_view.py` (its self-test plants
`inventory_schema.register_determinations` to prove the view opens no Markdown), `conformance-suite/harness/generate.py`
(none: the completeness report reads section 7's keys through `Schema.register_items`, which reads the registers' extract,
never the Markdown). Data that names it: `tests/version-matrix/inventory-schema.json`
(`anchor-template` `docs/CONFORMANCE.md#{rule-id}` and `#DRV-{rule-id}`, and the anchor pattern of the
`docs/CONFORMANCE.md` key), `scripts/spec/data/cite-resolve-baseline/` (the CITATIONS audit's debt, one file per source keyed by
LINE, with entries for `docs/CONFORMANCE.md`). Its lane: `docs/**/*.md` is inert (`inert_lane.MARKDOWN_ENTRY`).

**Who names it** (`git grep -c "CONFORMANCE\.md" -- src tests scripts docs .claude conformance-suite`):
4,184 mentions in 2,327 files; 62 of them are string literals in `src/` that a user reads (`git grep -n
"\"[^\"]*CONFORMANCE\.md[^\"]*\"" -- src`: diagnostics, and the CLI's "The register is docs/CONFORMANCE.md 3.2." at
`Program.cs:160`); and the instructions that tell an agent where to WRITE a determination: CLAUDE.md rule 1, the
`spec-lookup` skill, the workstream templates `dispatch-spec-implementer.md` (line 65, rendered into every implementer
spec), `golden-lane-brief.md`, `cloud-adjudicate-brief.md` and `wf_lane3_adjudicate.js`, and the issue template
`.github/ISSUE_TEMPLATE/conformance_finding.yml` (`rg -l "CONFORMANCE\.md" .claude CLAUDE.md PROMPT.md .github`;
MANDATORY-PRACTICES and `land-a-fix` do not name it).

**Four steps, so the readers move before the storage does and the storage is regular before it is cut.**

*Step A — the one reader — LANDED, with the corrections below.* `scripts/spec/conformance_source.py` becomes the ONE module that opens the
conformance document: `load(root) -> Conformance`, with `.section(number) -> Section` (its heading, its preamble, its
entries, its epilogue), `.rows(number) -> list[list[str]]` (a table section's rows, cells in column order, keyed by the
first cell), `.determinations -> dict[key, Determination]` (sections 3 and 3.1), `.text` (the whole, for a search).
Step A implements it over today's `docs/CONFORMANCE.md`, by moving the parsers into it (`register_cells`,
`register_section`, `register_section_at`, `register_determinations` from `inventory_schema.py`; `gen_ledger.py`'s
posture-by-heading; `differential_fuzz.py`'s section 5 table; the section and row reads of `docchecks/register.py` and
`docchecks/facts.py`; `docchecks/common.CONFORMANCE` and its readers in `docchecks/design.py`), and re-points every
reader above at it, `inventory_view.py`'s planted probe included (it plants the reader's new name). Nothing else
changes: the oracle is the readers' own outputs, byte for byte, before and after — `doc_audits.py --write-register`
writes the same extract, `audit_annex_a1.py --json`, `audit_derivations.py --check`, `gen_ledger.py --check` and
`differential_fuzz.py`'s declined-module set give the same answers, the cases of every reader pass, and `git grep -n
'CONFORMANCE.md'` over `scripts/` and `conformance-suite/harness/` finds a PATH only in `conformance_source.py`
(comments and messages may still name the document). **The lane fact, corrected in step A (rule 5: the design's estimate was wrong).** The design first said `generate.py`'s
completeness report reads the register and so needs a lazy import of `conformance_source` and a CODE_READS entry. It does
not: the report asks `Schema.register_items()`, which reads the registers' EXTRACT (`inventory_schema.register_extract`), and
`inventory_schema.py` never opened the Markdown for the state rule. So `generate.py` is untouched, `conformance_source.py` is in
no compiler test's import closure, and `scripts/inert_lane.py` gains no CODE_READS entry: the entry the design asked for would
name a reader that does not exist, and the INERT LANE audit refuses a stale entry as it refuses a missing one. The one place
`inventory_schema.py` DID open the document was `DerivedSelector.register` (the `determination-prefix` arm, through
`register_determinations()` from disk); it now reads `Schema.register_leads`, the extract's `annexA1` leads, and
`register_determinations`, `register_section*`, `section7_rows*` and `derivation_rows` are deleted from it. The reader's API as built
names the §7 map `Conformance.a1_determinations()` and the typed rows `a1_rows()`, `a1_rows_at()` and `derivation_rows(number)`
beside the design's `section`, `rows` and `text`; the `determinations` property over sections 3 and 3.1 waits for step B1, which
is what keys them (50 of the 125 bullets carry no key today, so a reader of them cannot exist before it).

*Step B1 — the document made regular, in place.* Before any cut, `docs/CONFORMANCE.md` is put in the exact
shape the renderer writes, inside the one file, with the readers of step A as the oracle:
- every top-level bullet of sections 3 and 3.1 opens with a key: the 50 that carry none get a `D-<KEY>` (the subject in
  upper case, hyphenated, unique in the document; the old opening words stay as the title after the key), and the old
  title → new key table is the step's dated kb/Work file, so a reader who knew an entry by its words finds its key;
- each section's entries are in the order the renderer writes (natural key order: `DOC-A.1-9` before `DOC-A.1-10`;
  section 4's facilities keep their written order, which step B2 records as `order:`);
- text after a section's entries is classified, every block: a block that states a determination about one subject
  becomes a keyed entry of that section (the blocks of section 4's 720-line tail, each a claim about one facility or
  rule); a block that is the extended prose of one table row becomes that row's BODY, written after the table under a
  `#### <key>` heading in key order (section 7's 70 lines are the body of `DOC-A.1-56`); and a block that speaks for the
  whole section (section 2's and section 5's trailing lines) becomes the section's EPILOGUE, after a fixed marker line
  `<!-- conformance: epilogue -->`;
- every subsection is one the reader lists: 3.7.1 is a section of its own (`docs/conformance/3.7.1/` in step B2).
`conformance_source.py --check` (added here) refuses an entry with no key, a duplicate key, entries out of order, text
after a section's entries outside its row bodies or its epilogue, and a heading the reader does not list; the DOC AUDITS
run it (`docchecks/register.py`). The oracle: the readers' outputs equal step A's, compared as sets wherever an output
lists rows in document order, because the reorder may move rows (the extract's `annexA1` and `derivations` lists among
them: if `doc_audits.py --write-register` writes them in document order, this step makes it write them in key order, so
the extract is order-stable from here on and the cut cannot move it); the multiset of the document's non-blank lines before and after differs ONLY on the 50 bullet lines that gained a key
(each old line gone and its keyed line, the same text after the key, added), the `#### <key>` headings and the epilogue
markers (the diff of the two multisets is in the report, so prose that moved
is proven moved and none lost); the CITATIONS audit GREEN. The 50 new keys are new anchors; no citation names them yet.

**Step B1 as built (LANDED; rule 5: what the survey above did not say).** The document had grown a section
3.11 and tables inside 3.3 to 3.11, and sections 2 and 5 had no line after their tables. `conformance_source.KINDS` names
the kind of every section that has entries: BULLETS (3, 3.1: `- **D-<KEY>`), TABLE (2, 3.2, 5, 7, 8: a row keyed by its
first cell, backticks stripped, so 3.2's `` `usage-comp-1` `` is `usage-comp-1`) and BLOCKS (4); every other numbered
section is PROSE, its whole text a preamble, a table in it included (3.3 to 3.11 stay one `index.md` each in step B2).
Section 4's entries are spelled `#### <key>` blocks in the monolith, the one keyed form a prose entry can take (27 of them:
`MCS`, `COMMIT-AND-ROLLBACK`, `VALIDATE`, `SCREEN`, `OO-OPTIONAL-ITEMS`, `LOCALE` and one per `⚖ DETERMINATION` block,
the second determination that ran on inside `OPTIONS-INITIALIZE-NUMERIC`'s blockquote split out as
`OPTIONS-INITIALIZE-HEX-LITERAL`); its two `⚠` paragraphs about the whole section (the WARNING band's witnesses, the three
modules with no item) are its epilogue. Section 3.2's tail is the body of `set-program-pointer-to-entry` and an epilogue
("What is not a row, and why"); section 7's is the body of `DOC-A.1-56`. **The layout is checked too**: `render_section`
(heading, preamble, entries, bodies, marker, epilogue, one blank line between parts) is the one layout, `check` refuses a
document that is not `render` of its own parse, and step B2's `conformance_doc.py` renders through it, so the
byte-identical cut is a property `--check` already holds. The reader's §3 map is the method `determinations()`; `shape(n)`,
`own_section(n)`, `natural_key` and `render` are the rest of the API B2 keeps. The extract writes `annexA1` and
`derivations` in natural key order whatever the document holds (`docchecks/register.build_extract`). Two things outside
the document moved with it: `audit_annex_a1.py` counts a row body's `#### DOC-A.1-<n>` heading as its row's own key, and
the CITATIONS audit reads no context across table rows (`audit_code_citations.context_of`): sorting section 7 put a row
under a neighbour that names a wrong citation, and that neighbour's prose had been excusing whichever row followed it.

*Step B2 — the storage.* The tree holds the document's sources under `docs/conformance/`, ONE mechanism for
every section: a section is a directory named by its number, holding `index.md` (frontmatter `heading:`, and for a table
section `columns:`; its body is the section's preamble prose), an optional `epilogue.md` (the text after the epilogue
marker), and, for a section that has entries, one file per entry named by the entry's key:

| Section | Directory | Entry files (key) |
|---|---|---|
| 1 summary, 6 maintenance | `docs/conformance/1/`, `docs/conformance/6/` | none: `index.md` only |
| 2 the A.3 dispositions | `docs/conformance/2/` | `A.3-<item>.md` (the item number), frontmatter `cells:` |
| 3 the determinations | `docs/conformance/3/` | `D-<KEY>.md`, frontmatter `title:`, `notes:` (the kb/Work ids); body as written |
| 3.1 the A.2 undefined cases | `docs/conformance/3.1/` | `D-<KEY>.md`, as section 3 |
| 3.2 the extensions | `docs/conformance/3.2/` | `<Id>.md`, frontmatter `cells:` |
| 3.3 to 3.10 and 3.7.1, the COBOL-85 determinations | `docs/conformance/3.3/` … `3.10/`, `3.7.1/` | none: `index.md` only (each is one prose section) |
| 4 the documented-non-support facilities | `docs/conformance/4/` | `<key>.md` (MCS, commit-and-rollback, VALIDATE, screen, and the keyed blocks of B1), frontmatter `order:` |
| 5 the A.4 dispositions | `docs/conformance/5/` | `A.4-<n>.md`, frontmatter `cells:` |
| 7 the A.1 register | `docs/conformance/7/` | `DOC-A.1-<item>.md`, frontmatter `cells:`; a body when the row has one |
| 8 the derivations | `docs/conformance/8/` | `DRV-<rule-id>.md`, frontmatter `cells:`; a body when the row has one |
| 9 the COBOL-85 conformance statement | `docs/conformance/9/` | none: `index.md` only, frontmatter `generated: "conformance_1985"` |
| 9.1 the rules the COBOL-85 claim does not support | `docs/conformance/9.1/` | `<rule-id>.md`, frontmatter `cells:` |
| 9.2, 9.3 the COBOL-85 hardware components and character set | `docs/conformance/9.2/`, `9.3/` | none: `index.md` only |

A section may be partly COMPUTED: an index whose frontmatter names a generator of
`conformance_source.GENERATORS` (`generated:`) has the text the generator computes from tracked data appended to its
preamble in the rendered whole (the view, the package's copy, `problems`), and the generator's findings are the sources'
findings, so `conformance_doc.py --check` fails when the computed part and the hand-written parts it holds to disagree. A reader's `load` takes the frame alone: the computed text holds no register row,
determination or key, and computing it reads the inventory view, whose state rule reads the registers, so a reader that
computed it would pay for the view on every load and could reach the view computed from the document. Section 9 is
the one such section: `scripts/spec/conformance_1985.py` computes the COBOL-85 claim from the 1985 inventory and holds
section 9.1's rows to the rules the claim does not support, both ways (DESIGN-spec-conformance-review.md section 10.2,
slice 6). A computed text is never committed, so it cannot go stale and two landings never collide on it.

Every keyed entry is its own file, so two landings that add or edit different determinations or rows touch different
files and plain git merges them (PB5110's rule, which supersedes the keyed-table driver this section first planned for
sections 7 and 8; `RegistryShapeDriftTests`'s one-entry-per-file rule gains these directories). A NEW determination is a
`D-<KEY>` file; a new numbered subsection of section 3 is a new `docs/conformance/3.<n>/`, and two branches that pick
the same number fail `--check` in the merge group (one is renumbered by its finisher), which is why the design prefers a
keyed determination to a new numbered one. With one file per row, two A.1 notes claim different files, so the planner needs no row-key partition of a keyed table. `conformance_source.py` reads the directories (step B2 replaces step A's parser with this reader and keeps
the API), and **`scripts/spec/conformance_doc.py`** renders the whole: the sections in number order, each heading,
preamble, its entries in key order (section 4 by `order:`), a table section as a Markdown table with `columns:` as its
header followed by its rows' bodies under `#### <key>`, then the epilogue. `--check` renders in memory and refuses a
malformed frontmatter, a duplicate key, a key that is not its file's name, a duplicate section number, and a row whose
cell count is not its `columns:` count. The first draft's generated index at the top of section 3 is dropped: the
monolith never had one, so the byte-identical oracle could not prove it, and it would be a second copy of every title.

**The rendered whole is a VIEW, not tracked.** `docs/CONFORMANCE.md` becomes one row of `scripts/rendered_views.py`
`VIEWS` (`View("conformance", "docs/CONFORMANCE.md", _py("scripts/spec/conformance_doc.py", "--out", "{out}"),
_py("scripts/spec/conformance_doc.py", "--check"))`), gitignored, rendered by the session probe with the other light
views. A gitignored file can swallow an edit with no `git status` line, so step B2 closes every path that leads a
person or an agent to edit or trust the view:
- **The stamp.** `rendered_views.py` writes, as the first line of every in-tree FILE view it renders, `<!-- GENERATED
  by <generator> from <sources>; body sha256 <digest>. Do not edit: edit the sources and run python
  scripts/rendered_views.py <name>. -->` (for this view the sources are `docs/conformance/`, and the line says so). The
  stamp is the registry's, not each generator's, so every view has it (`DRIFT_RULES.md` and `DIAGNOSTICS.md` too).
- **The guard: rule (e), NOT EDITED.** `rendered_views.py --check` (a gate audit and CI's `audits` job) is RED when a
  file at an in-tree view's path has no stamp, or a body whose digest is not the stamp's: a hand edit, named with the
  remedy (carry the change into the source file it belongs to, then re-render). A render refuses to overwrite such a
  file, so a re-render cannot lose the edit either. A view that is merely STALE (its sources changed since it was
  rendered, its body untouched) is not RED: nothing is lost, and the next render replaces it. Decided against the
  stricter "RED unless it is the current render": after every pull it turns a gate red on a file nobody touched, and
  the reflex it trains (re-render to clear it) is the one that would overwrite an edit. "ABSENT IS NEVER STALE" stays.
- **Every instruction that names a place to write a determination** points at `docs/conformance/` in the same
  landing: CLAUDE.md rule 1 ("documented in `docs/conformance/`"), the `spec-lookup` skill, `dispatch-spec-implementer.md`
  ("a DOC-A.1 row closes only when `docs/conformance/7/DOC-A.1-<item>.md` carries its determination"),
  `golden-lane-brief.md`, `cloud-adjudicate-brief.md`, `wf_lane3_adjudicate.js`, the issue template,
  `docs/DOC_INDEX.md`, `docs/REARCHITECTURE_PLAN.md`'s section on the conformance documentation and
  `DESIGN-test-build-ci.md` section 3.17.4. The step re-runs the sweep above and the imperative one, `rg -n -i
  "(add|record|write|document|carr)[a-z]* .{0,60}CONFORMANCE\.md" .claude CLAUDE.md PROMPT.md .github docs`, and moves
  every instruction it finds.
- **Links and citations are two things.** A Markdown LINK GitHub resolves in the tree (`[docs/CONFORMANCE.md]
  (docs/CONFORMANCE.md)`) would be a dead link, so every link moves to `docs/conformance/` (README.md lines 10, 145, 191
  and 224; the seven `docs/manual/` pages, `rg -l CONFORMANCE.md README.md docs/manual`), whose `README.md` (static,
  hand-written: what the directory is, how to render the whole, one line per section) GitHub shows as the directory's
  page. A text CITATION (`docs/CONFORMANCE.md §3 D-SWK`, `CONFORMANCE.md#DRV-GR-14.9.5.4-11`) names the conformance
  statement by section and anchor and does not move (below), in the manual as everywhere.
- **The 62 product strings keep naming `docs/CONFORMANCE.md`**, and what they name is decided: the PUBLISHED conformance
  statement, the user documentation §2023:4.2.16 requires "by specification in at least one form of documentation", which is the rendered view in every checkout and is
  rendered into the NuGet package and the documentation build at pack time, so a user
  who reads a diagnostic finds the file in what they installed. No diagnostic, golden or CLI text changes.

**The counter-argument, and why it was not taken.** The adversarial review argued for keeping the render
TRACKED: it is the product's conformance statement, what an auditor or a user reads on GitHub; 4,184 citations, 62
compiler and CLI strings and CLAUDE.md name the path; `git log` and `blame` of a determination stay readable at one path;
and a hand edit to a tracked render shows in `git status` and fails the generator's `--check`, where a gitignored one is
lost silently. Not taken, because a tracked render that every determination landing regenerates IS the collision this
step removes: each such branch's diff carries the whole file again (137 of the 161 holds in 14 days were on the whole
file), and two renders that git merges line by line differ from the render of the merged sources, so the merge group
bounces on a file no one edited (rendered_views rule (a), DESIGN-test-build-ci.md section 3.17.4, and the DEVLOG and
`DIAGNOSTICS.md` precedent). The losses it names are each closed another way: the silent edit by the stamp and rule (e);
the reader on GitHub by `docs/conformance/README.md` and the published statement in the package; the strings by
the decision above; history by `git log --follow` across the migration commit, which names each entry's origin.

**Citations do not move, and are checked.** About 4,200 mentions name the document by section and anchor
(`docs/CONFORMANCE.md §3 D-SWK`, `docs/CONFORMANCE.md#DRV-GR-14.9.5.4-11`, `#DOC-A.1-n`). The renderer fixes the section
numbers and makes every key an anchor, so each still names exactly one place. A sweep of them would touch 2,327 files
and meet every branch in flight; it is not made. Step B2 adds an arm to the CITATIONS audit (`audit_code_citations.py`,
the one citation population and its one exemption, `citation.EXAMPLE_MARKER`): every `CONFORMANCE.md §N` and
`CONFORMANCE.md#ANCHOR` in the files it reads resolves to a section or a key of `conformance_source.load`. Its scope is <!-- citation-audit: example -->
the audit's, so the inventory records and the case tables under `tests/version-matrix/` and `tests/doc-facts/` (whose
`derivation` and `code-location` anchors the inventory audit, `docchecks/inventory.py`, resolves, and whose planted bad
anchors such as `derivation-parity-cases.json`'s `#DRV-GR-14.9.5.4-77` are that audit's cases) are not its population.
**It is red today, so the step burns the debt down before the arm turns on**, in a commit of its own ahead of the one
that adds the arm: the citations of a section the document does not have, each a misattribution of the standard's
clause (the spelling `CONFORMANCE.md §` followed by the standard's `4.2.16`, 11 in source, docs and tests; a section
`7.3`, 4; `#4.2.16`, `#7`, `#A.4.2`, `#A.4.9`) are
rewritten to what each means (`§2023:4.2.16`, or the document's section or key the sentence is about), the planted
fixtures in code files the audit reads (`#DOC-A.1-999`, `#ANCHOR`, `#DOC-A.1-n` in self-tests and docstrings) carry the
marker, and the arm then turns on GREEN with no baseline. The runtime string at `CobolNum.cs:334` is one of the 11: its
text changes, and the step re-blesses any golden that prints it. The inventory's computed `derivation` and
`code-location` anchors are unchanged.

**The migration** is one script, `scripts/spec/conformance_migrate.py`, run once by step B2's landing and deleted by it
(the `devlog_migrate.py` shape): it cuts the normalised monolith into `docs/conformance/`, and the proof is
`conformance_doc.py --out` rendering byte-identical to the normalised file, the stamp line aside (the implementer commits
the empty diff). The same landing re-keys `cite-resolve-baseline.json`'s entries from `docs/CONFORMANCE.md:<line>` to
the source file and line the migration moved each citation to (the multiset of citation and failure kind unchanged;
`audit_code_citations.py --check` GREEN), updates `inventory-schema.json`'s anchor pattern only if a key spelling changed
(it should not: B1 fixed the keys), and moves every instruction and link listed above.

**Step B2 as built, commits 1 and 2 (rule 5: where the table above was wrong).** The storage is the
table's with four corrections. (1) A determination's file is the bullet AS WRITTEN with no frontmatter: a `title:` would
be a second copy of the bullet's own opening words, and `notes:` a second copy of the kb/Work ids its text already names.
(2) Frontmatter values are JSON, one `<name>: <value>` a line (`conformance_source.frontmatter`): a heading's quotes and a
cell's pipes need no escaping of their own, every value is also YAML, and a malformed line is a finding naming the file.
A table row's file holds `cells:` and, for a row with extended prose, that prose as its body; a table's separator is
always `|---|`, so `columns:` is the whole head. (3) The text before section 1 is `docs/conformance/head.md`, and a key
with an en dash (an A.3 range, `28–30`) is stored as `28-30.md` (`conformance_source.file_name`), so every tracked path
stays ASCII. (4) The one-entry-per-file rule is NOT a `RegistryShapeDriftTests` case: a compiler test that opened these
Markdown files would make them test inputs, which is forbidden; `conformance_doc.py --check` (a DOC AUDITS check
through `conformance_source.problems`, and `rendered_views.py --check`'s rule (d)) refuses a key that is not its file's
name, a row whose cells are not its columns, a malformed frontmatter, two blocks of one `order:`, an entry file in a prose
section and a stray file or directory. `load(root)` renders the sources (`read_sources`) and parses the result, so every
reader's API is unchanged and the reader is still the one module that opens the document's storage. The migration read
the B1 monolith from `HEAD` (the working tree's copy is the stamped view by then), cut it into 514 files, proved the
render byte-identical (1,363,844 bytes) and was deleted in the next commit. The stamp is `rendered_views.stamp_line`
(the generator, `View.sources`, the body's sha256, the remedy) on every in-tree FILE view (`View.stamped`), and rule (e)
is `rendered_views.edited`. A host checkout that holds an UNSTAMPED render from before this step (`docs/DRIFT_RULES.md`,
`docs/DIAGNOSTICS.md`) is RED under rule (e) once: delete the file and render it again. The CITATIONS audit's
`cite-resolve-baseline.json` was re-keyed in commit 2, not 3 (the cut moved the 40 citations, and the audit is RED
until they are re-keyed), and its BARE check reads a source file's own sections as the statement's directories
(`audit_code_citations.conformance_sections`).

**Step B2 as built, commit 3.** The instructions that name a place to write a determination point at
`docs/conformance/` (CLAUDE.md rule 1, `spec-lookup`, `dispatch-spec-implementer.md`, `golden-lane-brief.md`,
`cloud-adjudicate-brief.md` with the render command, the issue template, `DOC_INDEX.md`, the plan's section 15 exit
criterion and `DESIGN-test-build-ci.md` section 3.17.4); README.md's three links and its tree listing name the directory.
The imperative sweep's other hits are citations of the statement (`documented in docs/CONFORMANCE.md §7`), which do not
move; `wf_lane3_adjudicate.js` names the statement only to be read, and `session_probe.py` renders the view at every
session start. The conformance arm is `audit_code_citations.conformance_findings` (kind `CONFORMANCE`, over PHANTOM's
population, against `conformance_sections` and `Conformance.keys`), GREEN with no baseline. Two decisions the burn-down
left to it: an anchor followed at once by `<` or `{` is a TEMPLATE (`#DOC-A.1-<n>`), never a citation (the anchor is
matched possessively, so the template is not read as its prefix), and a kb/Work note's body is not its population
(CLAUDE.md rule 8 keeps a filed note's prose its owner's history, as the DEVLOG is). Two notes sited on different row files do not meet under the partition's rule; two on one row file do.

*Step C — the published statement.* The package and the documentation build carry the rendered
`docs/CONFORMANCE.md`: a pack-time MSBuild target in `Directory.Build.props` runs `conformance_doc.py --out` into the
intermediate directory and packs it at `docs/CONFORMANCE.md` beside `LICENSE` (the one `Pack="true"` item today), and
the manual's build renders it beside the manual. Oracle: `dotnet pack` of the tool package holds the file, byte-identical
to the checkout's render (stamp aside), and `conformance_doc.py --check` GREEN. Publishing the package stays the
owner's (CLAUDE.md, Ownership).

**Step C as built (LANDED; rule 5: where the step above was wrong).** The target is
`CobolPackConformanceStatement` in `Directory.Build.props`, joined to NuGet's own extension point
`TargetsForTfmSpecificContentInPackage`, so it runs only inside a pack and adds the render as a `TfmSpecificPackageFile`
at `docs/CONFORMANCE.md`; it renders UNSTAMPED (the stamp's remedy names a checkout's command, which a package user has
not got). Every packable project carries it, as every one carries `LICENSE`, so the library packages hold the statement
the tool's messages name too. There is no tool package by that name yet: the CLI packs as `cobol` (no `PackageId` or
`PackAsTool` is set), so the oracle ran on it and on `WiseOwl.Cobol.Runtime`: both hold `docs/CONFORMANCE.md` whose
sha256 is the checkout view's stamped body digest, and a planted malformed entry file fails the pack with
`conformance_doc.py`'s refusal (MSB3073). **There is no manual build**: `docs/manual/` is hand-written Markdown that no
script or workflow builds, so the half of the step that renders the statement beside the manual has nothing to join; the
manual's index says the packages carry the statement, and whichever change adds the manual's publication renders it
there through the same `conformance_doc.py --out`.

### 16.9 `PublicAPI.Unshipped.txt`: one order, one module, no driver

The public-API baselines have no custom merge driver (owner decision, kb/Work PB5110: "No custom merge
drivers are required"): the file merges by plain git, and
`landing_check.py`'s arm 0b (`baseline_stops`, `is_symbol_baseline`, `baseline_duplicates`) stops a landing whose tree
lists a symbol twice (RS0025 fails the Release build on one; plain git keeps a symbol twice when two branches add it at
different places).

**What costs:** many landings change `src/WiseOwl.Cobol.Runtime/PublicAPI.Unshipped.txt`, and the file is in no order, so a
branch appends its symbols at the end and any two branches that add symbols meet at the same lines. **Decision: the
Unshipped baselines keep ONE order** — the `#nullable enable` header, then the lines in ordinal order (`#` 0x23 and
`*REMOVED*`'s `*` 0x2A sort before every symbol, so one ordinal sort of the whole file keeps the header first) — so two branches that add different symbols insert them at different places and plain git
merges them, two that add the same symbol make the same edit and merge clean, and an ordered file cannot hold a duplicate. **`scripts/public_api_baselines.py`** becomes the one module of the baselines' rules:
`SYMBOL_BASELINE`, `is_symbol_baseline`, `baseline_texts`, `baseline_duplicates` and `baseline_stops` are there
(`landing_check.py`'s arm 0b calls `public_api_baselines.baseline_stops`, the only name it uses), and it adds `order_problems` (an Unshipped baseline out of
order) and `--check` (the tree's baselines: duplicates and order) and `--write` (puts each Unshipped baseline in order:
the one fixer). `--check` is a gate audit, `PUBLIC API BASELINES` in `gate.py`'s `AUDITS` and in CI's `audits` job, the SAME list (`ci_audits_not_in_gate`). Its
cases are case files under `scripts/selftests/public_api_baselines/`. **The order is
the audit's, not the analyzer's**: whatever order the RS0016 code fix ("Add to public API") inserts a line in, the
audit is the authority and `--write` is the fixer, so the design does not depend on the code fix's behavior and nothing
about it is left to confirm. `PublicAPI.Shipped.txt` keeps its
order: it feeds the runtime ABI pin's `runtime-hash` line by line (`scripts/abi_pin.py`), and it changes only at a
release. Oracle: the Unshipped file's line multiset unchanged by the one-time `--write`; the solution builds with no
RS0016, RS0017 or RS0025; `landing_check.py`'s and the new module's cases GREEN.

### 16.10 The order, the waves and the import DAG

Each step is one kb/Work note (`cluster: ["PB3726"]`, `tier: ["PB3726:<n>"]`, `process_only: true`), dispatched as a
group claiming its files WHOLE — each code file in its `**Sites:**` block named with `(whole: why)` or swept by a glob, no
member partition. A whole claim meets nothing (`inflight.hold`, kb/Work PB6985), so these steps hold no other group
out of a wave; a real conflict is repaired at landing by a conflict finisher (PB3726 "Sequencing with the loop"). The
loop never plans this cluster.

**The steps are strictly serial: ONE PB3726 step per wave, one `blocked_by` chain.** Nearly every step updates
`docs/DOC_INDEX.md` and this document (CLAUDE.md rule 6), so a pair that truly shares no file is the exception.
`REMAINING` is a set, one path per line (section 16.2 of this document), so two branches that change the population
edit different lines. The case layout is FIRST, so every later step writes its cases as case files and never adds an
in-file self-test the ratchet would have to admit. A split waits for its own script's cases-out step, because the
split's oracle is then a set of case files the split only re-imports.

The import DAG the splits create, which `script_layering.py` holds (its `LINES`, `NODES` and `SPLITS` are the one
declaration; an arrow is "imports", a module imports only what is to its left on a line it stands on, a comma joins one
tier whose modules never import each other, every module of `scripts/orchestrator/` may import the gate's modules of
`scripts/`, and a module not drawn here is not constrained). Each split declares its own line in its landing; where the
code forces a different arrow, the design follows the code and records why:

    scripts/:              gate_verdict ← gate_runs ← gate_audits ← gate_host ← gate_reuse, gate_generated ← gate_legs ← gate
                           lane_classification ← source_reads, inert_watch ← inert_lane
    scripts/orchestrator/: coord ← reports ← branch_classify ← review_coverage ← branch_lifecycle ← branch_survey ← prune_worktrees (CLI)
                           coord ← reports ← branch_classify ← inflight ← clusters ← groups ← dispatch_ledger ← plan_wave (CLI)
                           inflight, clusters ← branch_survey
                           review_coverage, branch_lifecycle, branch_survey, prune_worktrees ← plan_wave
                           coord ← landing_verdict ← land_checks, land_tree, land_evidence, land_queue ← enqueue
                           coord ← landing_verdict, lane_state ← conflict_brief, lane_decide, lane_bounce ← lane_watch ← lane_status ← land_lane ← review_lane
                           coord ← reports ← review_lane

A module whose split has not landed STANDS FOR the modules its split creates (`SPLITS`): its own imports are that split's
to check, and an import of it is allowed wherever an import of one of those modules is. A declared module must exist, and a split is all or nothing (once one module of a split exists, every one does).
The review lane reads the report reader beside the landing lane's survey: it starts a turned-back branch's finisher from
the report's own turn-back record, whose headings are the report reader's (`reports.TURN_BACKS`;
DESIGN-landing-pipeline.md section 7.4).

### 16.11 What each document says

The component table (section 2), section 12, `docs/DOC_INDEX.md`, `DESIGN-test-build-ci.md` §3.14.10 and section 3.17.4,
MANDATORY-PRACTICES' I-rules, the `gate`, `workstream`, `kb-sync`, `land-a-fix` and `spec-lookup` skills and every
instruction that names a place to WRITE a determination (`docs/conformance/`, section 16.8) describe the modules and the
case layout as they are, in the change that moves them. Nothing in this section is a worklist: the steps are the kb/Work
notes, and `python scripts/spec/work.py next --cluster PB3726` is their order.

### 16.12 `inert_lane.py` → the lanes' modules (`scripts/`)

`inert_lane.py`'s hunks meet in the `Classification` class and the `CLASSIFICATION` data: the one place every new READ, CODE_READS or TOOLING_READS path is declared, appended at the end
of its category by every branch.

| Module | The job it owns | What moves there |
|---|---|---|
| `lane_classification.py` | THE lanes and the one classification of a path: the declaration and the classifier, and the git reads of the paths it classifies | `REPO`, `listing_glob`, `under`, `MARKDOWN_ENTRY`, `LANES`, `TEST_FREE_LANES`, `Lane`, `Classification` (with `order_findings`), `CLASSIFICATION`, `changed`, `tracked` |
| `source_reads.py` | What a build file, a compiler test's source or a script reads, statically: MSBuild `Exec` and properties, `TestRepo` calls, C# string lexing, the paths a declaration file names for a test, a Python import closure, the Markdown readers | `EXEC_RE`, `PROPERTY_RE`, `MSBUILD_REF_RE`, `SCRIPT_TOKEN_RE`, `TEST_REPO_RE`, `TEST_REPO_PREFIX`, `STRING_LITERAL_RE`, `SCRIPT_NAME_RE`, `ENUMERATE_RE`, `_repo_call_path`, `_repo_call_prefix`, `_listing_glob`, `path_literal_re`, `_build_readers`, `_test_readers`, `static_dir`, `static_names`, `_imports`, `_module_files`, `import_closure`, `PATH_DECLARATIONS`, `_declared_readers`, `code_readers`, `TESTS_MAY_NAME_MARKDOWN`, `STRING_START_RE`, `DOCS_WALK_RE`, `TREE_SCOPE_RE`, `_blank`, `csharp_parts`, `_lex`, `_lex_string`, `_balanced`, `markdown_readers` |
| `inert_watch.py` | The inotify watch of a whole-population test run | `IN_OPEN`, `IN_Q_OVERFLOW`, `IN_ISDIR`, `EVENT`, `WATCH_VERDICT`, `Watch`, `watch` |
| `inert_lane.py` (stays, the CLI) | `check`, `classify`, `watch`, `main` | `check(classification, root)`, `main` |

**Layout notes.** `Classification.check` needs the static reads and `source_reads.py` needs `under`, so the method would have been a cycle: `check` is a function of the CLI, taking the classification, and `Classification.order_findings` (the order rule) is called from it. `under` calls the listing-pattern glob, so `listing_glob` lives in `lane_classification.py` and `source_reads.py` imports it. `tracked` and `changed` are the classifier's own git reads (`watch_dirs` and `classify`'s input), so they and `REPO` live there too, and the CLI holds no `wiring` audit: it was the self-test's alone and is `scripts/selftests/inert_lane/test_wiring.py`. The three case files of the classification, the static reads and the watch stay in `scripts/selftests/inert_lane/`, importing the module that owns what they test. The gate imports `lane_classification` (its own line in `script_layering.py`).

The CLI and its commands do not change (`inert_lane.py check` is the INERT LANE audit; CI's Linux test steps and
`linux-gate.sh` run `inert_lane.py watch`). Every category of `CLASSIFICATION` is in key order
and `Classification.check` refuses a category out of order, so two branches that each declare a path add it at different
places and plain git merges them. Importers re-pointed (`rg -l "inert_lane" scripts .claude .github`): `gate.py` (or its
modules), `self_tests.py`, `self_test_inputs.py`, `self_test_clock.py`, `buildgraph.py`, `line_endings.py`,
`doc_audits.py`, `toolchain_audit.py`, `spec/work.py`, `orchestrator/land_lane.py`, the `gate` skill and MANDATORY-PRACTICES
(names only). The importer most likely missed is the one that reads `inert_lane.CLASSIFICATION` through an attribute after
`import inert_lane`; the implementer greps `inert_lane\.` as well as the import lines.

### 16.13 What this campaign does not do, and where it lives instead

- **The design documents `DESIGN-test-build-ci.md`, this document and MANDATORY-PRACTICES are not split.** Plain git
  merges edits to different sections and the loop's notes name their sections, so they cost almost nothing. A split
  would add a renderer, a view and a citation rule to save nothing measured. They stay one file each, as does
  `docs/REARCHITECTURE_PLAN.md`.
- **The compiler-side files that cost the loop the most holds** — `BinderDriver.cs`, `DESIGN-frontend-grammar.md`,
  `DiagnosticCatalog.cs`, `CobolErrorStrategy.cs`, `docs/DOC_INDEX.md`, `docs/VERSION_CHANGE_REFERENCE.md` — are not
  pipeline scripts: the architecture review's plan (`DESIGN-architecture-review.md`) owns them.
- **`work.py` and `audit_batch.py` are not split.** Their hunks spread over their
  definitions, so a split would not move a collision; their size is the
  architecture review's question. Their tests move with their batches.
- **PowerShell and bash self-tests** (16 `test_*.ps1` files, and the `.sh` files with a `--self-test)` case arm) keep the
  runner's rules as they are (`DESIGN-test-build-ci.md` §3.14): a `.ps1` test is already a standalone file per subject, and
  the case collector is Python's.
- **`tests/version-matrix/conformance-register.json`** stays one generated file: the compiler tests read it, and `doc_audits.py --write-register` regenerates it.
- **`PublicAPI.Shipped.txt`** keeps its order (§16.9: it feeds the ABI pin).
- **`self_test_arms.py`'s `DECLARED` and `gate_audits.AUDITS`** stay hand declarations: each names a design's requirement
  (an arm the design requires, an audit the gate runs), which no structure can derive; their churn is below the conflict cost of the rest.


## 17. Trains, grouping by cost, and the lean spec (kb/Work PB6357; owner decision)

The owner's measure: sixteen single-mechanism groups each paid a whole-population
gate (about 12 minutes, 29.5 k Conformance and 43 k Unit cases), a review, a merge-queue run, a DEVLOG entry and a ledger
publish, and the reviewer role alone was 72 % of a day's usage. The gate, the review, the queue run and the publish are
PER-LANDING costs that do not scale with the size of the fix, so the unit of landing is a TRAIN, and every drift between
the rule and the tooling is a test.

**17.1 The train (`scripts/orchestrator/train.py`).** An implementer runs only its targeted tests and the cheap audits and
reports `READY` (`reports.Report.ready`: never `finished`, so no review, finisher or landing reads it as DONE; the branch
survey names it `READY` where `train.py plan` takes it, by the same test, and IN FLIGHT once a train branch contains it or
a released train names it a member: DESIGN-landing-pipeline.md section 7.4). `train.py plan` lists the READY branches (the newest
report of a branch says READY and its HEAD is the tip, the tip is not on main, and no LIVE train carries it: `lane_import.carried_by_trains`,
a train whose report, pending or released, names it and whose branch exists unlanded) and the train they make: the first N, oldest
report first, whatever files they share (git merges independent edits to one file, so the merge is the
one test of a real overlap). Only THIS account's READY branches are offered (section 2.1): `ready_branches`
refuses another account's with OTHER ACCOUNT and one whose owner cannot be read with OWNER UNKNOWN, each named, and every
`Ready` carries its owner; `build` and `train_report` refuse members of two owners (`train_owner`), and the train's report
carries the owner in its account field. The solo refusal counts only this account's READY branches. `build` makes `train-<id>` from origin/main, merges each member with a merge commit, drops a
member whose merge conflicts to the next train, and writes the train's report as `w<wave>t<k>-<lead>-report.md.pending` (a `Train:` header, every member named; no reader
of reports sees a `.pending` file, so nothing reviews or lands a train the gate has not measured). The build-local
gate runs ONCE in the train's worktree (the train lane starts it, 17.6); `train.py release <id>` publishes the DONE report only when `enqueue.tested_locally`
finds a GREEN record covering the train's tip (a RED train stays unreleased until its own gate is GREEN).
The existing review lane then reviews that ONE branch, and the landing lane lands it with `enqueue.py land`, whose `devlog.py stamp` folds the members' pending entries into ONE DEVLOG entry. A red train
is located by PROBES of its failed checks (`train.locate`, DESIGN-landing-pipeline.md section 4): at its base first (a
check that fails there is MAIN RED and stops the line), with each member alone, then, when no probe reproduces it, at
the train's own head: passing there it is a flake the lane files as a kb/Work defect, red there again it is the
combination's and the train is split into trains of one. Attribution never gates the whole population (DESIGN-pipeline.md
5.2). The named branches drop to the next train, and the rest ride as its remainder train, gated once.
**The solo refusal:** `enqueue.py land <branch>` is refused (exit 18, a wait the landing lane retries once none waits; nothing ran, no report line) when the branch is no train and READY
branches it does not contain wait (`train.solo_refusal`; a branch a live train carries is not waiting: it waits on a gate or a
landing the loop runs); `--lane`, `--fix-first`, the owner's `--solo "<his words>"` and an INERT change (`train.inert_change`:
every changed path is one no test reads, so its gate is the audits alone and shares nothing) pass. The refusal
names who retries it: the landing lane steps only a branch a fix-lane report names (`train.lane_retries`), so for any other it
says NOTHING retries it and gives the command (the report-less notes branch `notes-pb6486-hang` waited with no retrier until an
operator wrote it a report). Every command that ends the wait is the loop's own (17.6), so exit 18 waits at most one train cycle.
**A train refused at enqueue** (exit 6, `enqueue.EXIT_REFUSED`: a landing check its gate did not run, such as the code
reads or the conformance suite, or NO ENTRY) is STOPPED like any other branch and is never dissolved for it
(DESIGN-landing-pipeline.md section 7.4): its released report, its members' reports, its gate record and its review stand,
and the train carries its members (`lane_import.carried_by_trains`) while it stands. The review lane's refusal finisher (4.9.1) fixes the
TRAIN's branch, briefed by the refusing check's own lines: those after the last `enqueue.CHECK_MARK` line (`run_checks`
announces each check, and stops at the first refusal) up to enqueue's own refusal line (`enqueue.refusing_output`); a
PASSING check's lines never count, since landing_check.py's in-flight overlap warnings name paths the refusal does not
concern. Its commits are gated, reviewed and landed as any finisher's. Only the stop's recovery exhausted (two
finishers that ended with the head unchanged) ends the train short of main: the REFUSAL hold PARKS it
(`train.park_released`: each member that takes the train's own commits, made on it after its build, turned back under
`## Train PARKED`, then the released report shelved `.red` under `## Parked`), so `lane_import.carried_by_trains` carries none of its
members and each other member rides the next train; the train's branch is deleted only once no member takes its
commits (DESIGN-landing-pipeline.md section 7.4). A member whose tip differs from the tip a live train merged is never carried by
it (`lane_import.carried_by_trains`): its newer READY report rides the next train.

**17.2 N is measured (`measured_params.py`, `landing_measure.py`).** The model: gates per fix ~ (1 + (1-(1-p)^N)) / N
(the train's gate, and its remainder's when it is red; attribution runs probes), which at p = 5 % is 0.12 at N = 12,
0.08 at 20, 0.06 at 30. N starts at `model_rules.json` `train.n_start`
(20); `train.py build` records each train (`train-runs.jsonl`: the N in force, size, fixes) and `train.py record` its
outcome and its gates (`train.record_outcome`: the GREEN or RED gate runs its own worktree recorded, REUSED answers and
NOT RUN left out, so a red fixed on the train branch and gated again counts; a red's attribution runs probes, never
a gate); `measured_params.train_n` shrinks N a quarter when more than half of the last trains at it
reded and grows it a quarter when the last three all passed and the latest was full, within `n_min`/`n_max`, and holds a new
N until `min_samples` trains have measured it. `landing_measure.py summary` prints gates per fix by train size, N in force and why.

**17.3 Groups are packed by cost, not one per file (owner correction, kb/Work PB6357's grouping-by-cost addendum).**
`clusters.pack_by_cost`, after `declare_fix_lane` (kb/Work PB6985): (1) the one rule: clusters whose declared claims share a
MEMBER (`inflight.hold`) are one unit, transitively, never split (`clusters.member_units`); a shared file, or a file
claimed whole (an unknown claim), joins nothing; (2) the packing, a PREFERENCE: each unit joins the first group it fits
that shares a FILE with it, else the first it fits of the same `area`, while the group holds at most `wave.pack_notes_cap`
notes and `wave.pack_files_cap` files; a unit over the cap is a group of its own. The same cap bounds fix_clusters'
clusters (`clusters.run_fix_clusters`) and the planner's join by a shared file (`plan(pack_cap=)`, `PlanState.join_cap`:
a group formed only by sharing a file never grows past it; only a shared member grows a group to `clusters.notes_cap`),
and it is never above `clusters.notes_cap`. Its seed, 3, is the measured knee of the
SPLIT rate by group size (`model_rules.json` `wave.pack_source`: 15% of groups of 1 to 3 notes split, 44% of 4 to 5, most
of 8 and more; an unfinished note is a failed attempt the planner holds for examination, kb/Work PB6983).
`landing_measure.py summary` prints conflicts per 100 landings (`conflicts_per_100`: train members dropped on a merge
conflict, recorded by `train.record_built` as `conflicted`, plus merge-queue bounces attributed to `conflict`): the
member-only partition is reverted if that rate doubles against its value when PB6985 landed. The cap is measured like N: `landing_measure.py group`
records each returned group's tokens by size (`group-fixes.jsonl`), and `measured_params.pack_cap` follows the size with
the lowest median tokens per fix (one more tried when the cap in force is the best). The packing takes only the notes that wait for nothing: `clusters.without_held` cut the others first (section 9.2), so no group it returns holds a note. Running work holds a note by
`inflight.hold` (a shared member, never a shared file), and `make_dispatch_specs.py` refuses a group whose notes or members are in a running ledger entry
(`dispatch_ledger.in_flight_overlaps`; an entry a report answered is finished work the group continues; an entry older than
`dispatch_ledger.STALE_DAYS` = 7 is pruned first).

**17.4 The lean spec.** The rendered spec carries only the group's content: notes, sites, report path, scratch, codes, stop
files, the Linux paragraph and an ORIENTATION the renderer computes (`orient.py` over the group's files, deduplicated and
capped; a failed run is an error). The standing rules live ONCE in `.claude/agents/cobol-implementer.md` (the work in order,
the checkpoint, the goldens, the register, the DEVLOG, the self-review, the report), where the public skills are read by need
(engineering-standards when a mechanism is added, dotnet-engineering for C#, spec-oracle for ISO semantics, variant-analysis for
a defect's siblings; each self-review agent when the diff warrants it). `check_practices.py` holds the split: the template
and the agent definition tell no implementer to run the whole-population gate, and each states its sentences once. Supervision:
a landing is a train, so the ledger-publish message (`--unless-pending`, one per main stamp) is one mail per train, and a group
waiting for a gate slot is `queued` or heartbeating, never a STALL (progress.py).

**17.5 The R2 review's models (kb/Work PB6357 item 5).** `wf_r2_review.js` picks the model per role, not per agent file:
finders, completeness passes, null examiners and the three lens skeptics run on Sonnet; Opus runs only the refuter that
adjudicates a finding the lens skeptics SPLIT on (`adjudicate-<pair>--c<j>.jsonl`, `r2_collect.py`: an adjudication decides a
split, the majority decides the rest). `r2_collect.py --launch --mix new|old|ab` selects the mix (`ab`: even pairs new, odd pairs
old, batch 2a's A/B), and `r2_cost.py --measure` records tokens per upheld finding per model family.

**17.6 The train lane: the loop runs the whole cycle (`scripts/orchestrator/train_lane.py`).** The train's commands need a
starter, or a READY branch waits for a train nothing builds and every non-train landing is refused exit 18 behind it. The
train lane is a deterministic script, no model and no agent turn, stepped by every landing-lane tick, so by the landing
driver's `land` step (section 4.9.2) (`land_lane.step_trains`, after the tick's stops and HALT, before it decides its
landings); a tick under a stop, HALT or OBSERVE runs its read-only half instead, which holds the open train and reads its
gate or probe back, journaling the read alone and saying what the acting tick will do with it (`land_lane.observe_trains`,
DESIGN-landing-pipeline.md section 9.2). Its state machine is DESIGN-landing-pipeline.md section 7, built: each train is ONE append-only journal,
`<coord>/train-lane/<account lane>/trains/<train id>.jsonl` (`train_state.py`: one writer, a sequence number per event, a
torn last line ignored), and the open train's phase is the fold of its journal; no cycle or history file is written beside
it (`hold.json` is the planner's own hold). Each phase's step (`train_lane.STEPS`) is an ENSURE that reads the world first
and appends the event that enters the next phase, so a crash before the append repeats a step that finds its work done:
**plan** (no open train; this account's READY branches only, `train_lane.foreign_skips` says the others) decides
membership BY THE MERGE before any train exists (`train.select`, `git merge-tree` in memory onto origin/main and the members
already chosen: clean, a member; conflicting with main, stale, its report SPLIT under `## Train merge CONFLICT`;
conflicting only with a chosen member, it waits READY, journaled `waits-on`), and opens a train (`planned`, with the tips
and the base, and a train of one with its possible partners) when `train.train_due` says the chosen are due (N of them,
two or more, ONE that no branch of its account could join, or ONE that has waited `model_rules.json`
`train.lone_wait_min`, or `train.docs_lone_wait_min` when its diff is only kb/, DEVLOG/ and docs/, while one could:
`train.possible_partners` over the rows of the landing tick's survey, DESIGN-landing-pipeline.md section 6.1); nobody
chosen, no train. **PLANNED** `train.build` on the planned base (a train already built is adopted, a half-built one
removed and built again; a merge that conflicts there is TrainError CONFLICT, the base moved: the train ends and the lane
plans again, nothing dropped). **BUILT** ONE gate of the train's worktree, `pwsh scripts/build-local.ps1 -Priority
BelowNormal` started detached as a `landing`-class gate, unless a gate of that worktree already runs or recorded since the
phase began (that gate is the launch). **GATING** the outcome read back from the gate's own records. **GREEN**
`train.release_train` (an ensure: a released report is the result), then **RELEASED**: recorded green, `finished`; the
review lane reviews the ONE branch and the landing lane lands it with one DEVLOG entry. A GREEN composed from a second
observation (a case or host a carried run of the tree could not judge, DESIGN-landing-pipeline.md section 3.1) journals
`unobserved` for each and waits in GREEN, the account told once, until an open kb/Work defect names each in
`flaky_cases`. **RED** the report
shelved (`train.shelve_train`, an ensure), then THE SEARCH of DESIGN-landing-pipeline.md section 4 (`train.locate`, pure;
`train_lane.search` runs it): **PROBING** a probe (scripts/probe.py, detached) of the gate's failed checks at the base, then
with each member alone, then, when no probe reproduces the red, at the train's own head, each answer journaled as
`probe` (a check the probed tree does not have, ABSENT, is not red there, and ABSENT at the base is not `main`'s). The
search ends
(**LOCATED**) on the members it names,
whose newest reports `train.mark_red` turns SPLIT (an ensure, from the train's own record, not the survey's reading of
the branch, DESIGN-landing-pipeline.md section 4; a member that is no READY branch at the tip the train merged, or
that a hand integration carries, is not marked), on MAIN RED (a
check that fails at the base: `main-red.json`, and no train is planned until a probe of the checks at a newer
`origin/main` finds each one passing or ABSENT there, but the train of the lane's fix of `main` alone: the review lane
starts a finisher job for `main` from the
record, the lane writes its branch READY, and its train's gate is the proof, DESIGN-landing-pipeline.md section 4.1), or
on nobody: a FLAKE (passing at the head: the lane files a kb/Work defect for each case, `train_lane.file_flake`; a
later train failing only flaked checks no open defect names is not searched, and the defect is filed again), or the
COMBINATION (red again at the head: the train is split, each member riding a train of its own on the current
`origin/main`, `train_lane.split_next`). The named members' train finishes carrying its REMAINDER (the members not
named), planned at once as the next train and gated once. A red that names no check (a host lost twice, `RED —
UNJUDGED TWICE`) names the member of a train of one and splits a longer train.
**UNJUDGED** a gate with no verdict about the train (NOT RUN, its gate dead, or HUNG: a hang is a sample, never a test red)
is relaunched once in the same worktree, where the pass carry runs only what it could not judge; the second time the train
is HELD an hour, kept with its worktree and its members, and gated again from try 1. The hung tests and the code on their
stacks go to the journal's `gate-read` as evidence and clear nobody. THE GUARD: a step that raises anything but KeyboardInterrupt (a TrainError, an
OSError, a SystemExit) is journaled `fault` and ends the tick; FAULT_MAX (3) in a row in one phase PARK the train (its
report shelved, the account told, the journal ended) and the next tick plans the next train, so a park never holds the
lane; members parked twice at one phase with one error type ride no train until a kb/Work note carrying that
`lane_fault` key is closed. `train.py` raises `train.TrainError`, never SystemExit, below `main`. `train_lane.py status`
prints the open train and the last ones and writes nothing; `train_lane.py step` run by hand takes the landing lane's tick
lock (`train_lane.hand_step`, DESIGN-landing-pipeline.md section 9.3), refuses under a stop, journals a hand event when it
acts, and the drift test holds every caller of `real_step` to a taker. A train the operator builds by hand is respected
(`lane_import.carried_by_trains` carries its members). The drift test (scripts/selftests/orchestrator/train_lane) extracts every command
the solo refusal, the landing lane's waits and a train report tell an operator to run and requires each in
`train_lane.STARTED_BY`, its starter reached from `step`; holds each phase's step to its row of
`train_lane.PHASE_EFFECTS`; and holds `no_exit_in_library`. The replay harness (`scripts/orchestrator/lane_replay.py`, its
incidents under `scripts/orchestrator/testdata/lane_replay/`) replays the recorded incidents and sweeps a crash before and
after every effect of every phase.

**17.7 The gate's audits before READY and before the train's gate.** A train gates the merged tree, so one
member's audit slip reds every member, and an implementer's cheap audits are the gate's own audits, not a hand-copied subset (work.py check, the semgrep verify,
check_practices): an audit red (RETIRED NAMES, LINE ENDINGS, CODE CITATIONS, BUILD TARGETS) before any test runs is a slip
its member could have seen in seconds. Three parts, one list. (1) `python scripts/gate.py --audits-only [--base <sha>]` (`gate.audits_only`)
is the gate's audit phase alone: the same base, measured tree and lane (`Host.lane`), the same change scope (`gate.audit_change`,
shared with `Gate._audits`) and the same `Host.audits` over `gate_audits.AUDITS`, with no lock, run directory, slot, build, test
host or record; it prints each red self-test's line the moment the runner says it (`gate_host.said_at_once`,
DESIGN-test-build-ci.md §3.14.10), then the gate's audit blocks and one verdict line, `=== GATE AUDITS: GREEN|RED — … ===`
(`gate_audits.AUDITS_VERDICT`). With `--audit <NAME>` (repeatable) it runs only the named audits, each alone and none
stopped by another's red (`gate.named_audits`, `Host.audits`' `only`); a name that is no audit of the tree is said
ABSENT (`gate_audits.ABSENT_AUDIT`), and the verdict is RED when a named audit is red (exit 1), NOT RUN when none is
and a name is absent (exit 2), else GREEN. The READY stamp runs it to judge the audits a red stopped, and the probe to
observe an audit at another commit (DESIGN-landing-pipeline.md sections 4 and 5.2). The drift test (`scripts/selftests/gate/test_audits_only.py`) plants the gate and the run over
one world and requires the same tooling flag and change scope at `Host.audits`, a body that names no audit, and the three READY
texts naming the command. (2) READY requires it GREEN at the committed head (`cobol-implementer.md` step 8, the dispatch-spec
template, the report template's Gate section). (3) `train.build` runs it on the merged train from the train's own tree
(`train.gate_audits`) before the gate: `train.parse_audits` reads the blocks as `Host.audits` prints them, and
`train.audit_offenders` names each member whose changed path (the register's included) a red audit's finding line spells; those
members are dropped with the audit, the path and the line through `train.mark_red` (their reports turn SPLIT under `## Train audits RED`, one of the turn-backs `reports.TURN_BACKS` names, as a red search's mark is under `## Train gate RED`, section 17.6: no plan retakes them, and the lane's turn-back finisher job answers each, DESIGN-landing-pipeline.md section 7.4), the train is reset to its base and rebuilt without
them, and the audits run again. A red no member's path explains (main's own, a prerequisite) drops nobody and is the gate's and
its probes', and so is a red of a `gate_audits.TEST_RUNS` audit (SELF-TESTS): a red self-test's lines name the test, the
inputs changed since its newest PASS and its traceback, none of which says which member broke it. The landing's code-read check is a gate audit too (`CODE READ LANDING`, `gate_audits.BASE_SCOPED`: handed the
gate's base), and so are the edges and comment-history checks (`EDGES LANDING`, `COMMENT HISTORY ADDED`), so READY and the pre-check see what `enqueue.py land` would refuse. The train's report carries the pre-check's verdict line. `train.release` writes the gated tip as the report's
HEAD (the build's head stays as `built`) and lists the commits made on the train after its build: a report whose HEAD is the
build's while fixes sit on the train describes no commit of the tip, and the survey would hold such trains IN FLIGHT, unseen by the
review lane.

## 18. The flow numbers and the id ratchet (`flow_numbers.py`, `id_ratchet.py`)

A change to the orchestrator, the planner, the gate's lanes or the loop is judged against these numbers, printed by one
command: `python scripts/orchestrator/flow_numbers.py [--days N] [--json]` (7 days by default). A tooling note states its
loss in them, or is retired.

| Number | Source | Definition |
|---|---|---|
| Compiler notes landed per day | `git log --first-parent -p` of `origin/main` over `kb/Work/PB*.md` | a commit that removes a non-terminal `status:` (`work.STATUSES` less `work.TERMINAL_STATUSES`) and adds `status: landed`, on a note whose `process_only`, read at that commit, is not true; process-only landings are counted beside it; a note git cannot show at the commit is counted and printed UNMEASURED |
| Hours, actionable to merged (median, p90) | the same commits and the notes' `filed` | merge time minus the start of the `filed` date; no actionable moment is recorded, so this is an upper bound and says so |
| Share of actionable notes waiting, and why | `plan_wave.py --dry-run --from-budget` | the plan record `plan_wave.py --json-out` writes (`plan_record`): waiting notes plus the notes of its skipped groups (the group cap, the budget, a missing predecessor), over those plus the notes of its planned groups; notes awaiting landing are not actionable; the reasons are grouped by their leading words |
| Dollars and gate minutes per landed note | `scripts/telemetry/usage_report.py` (`total_cost`), `landing_measure.py` records | the telemetry `cost_usd` of the events whose `event.timestamp` is inside the window, and the `local_gate_s` of landings merged in it, each over the compiler notes landed: tooling landings spend too, so they are in the numerator only |
| Duplicate work: notes on two live branches, per 100 notes landed | the fix-lane reports in `<coord>/scratch/reports` (both accounts), the dispatch ledger's `at` and `continues`, `landing-measurements.jsonl`, the train lane's history (`built` and `bisect` members), `git merge-base --is-ancestor` on `origin/main` | a note is carried by a report's branch when it is the report's lead or the report writes a `## PB<id>` section for it that does not say not started, made or done (a dispatch group's listed notes are only dispatched). A branch is a DUPLICATE when an earlier branch of the note was still live when it began (the dispatch time of its group, else its report's write time) and it does not continue that one. An earlier branch is not live when its newest report written before then says SPLIT, when it had merged before (the recorded merge of the branch, or of the train that carried it, else an ancestor of `origin/main`), or when the new branch's ledger group names it in `continues`; a BLOCKED, DONE or READY earlier branch is live. Per 100 is over all notes landed in the window. Reports written in the window count; the full reading (about half a minute of git) is kept in `<coord>/flow-numbers-duplicates.json` for `--brief`, with its age |
| Trains with no outcome, per 100 built | the train journals `<coord>/train-lane/<lane>/trains/<id>.jsonl` of every lane (train_state.py), and for a train older than them the lane's retired `history.jsonl` and `cycle.json` | a train (its `-b<n>` bisection subsets included) with a `built` event, or a `build-failed` event and no `built`, whose first event is inside the window; it has an outcome when a `finished` event says `green` or `red`, otherwise none: build-failed "nothing to build", parked, hung with no verdict, never finished. An open train (its journal's fold not terminal; in the retired record the train `cycle.json` names), younger than `IN_FLIGHT_MAX_H`, is in flight and counted in neither figure; an older one is a wedge and counts as no outcome |

An input that cannot be read prints `UNMEASURED` and the reason (git failing, the planner refusing or printing no plan, no
telemetry file for the window, no landing carrying a gate figure, no compiler note landed), worded by `why_unmeasured`: the
report, `--brief` and the lanes' health line all print it, on one line, so a figure reads one way wherever it is shown;
no figure falls back to a default; the per-100 figure of number 5 alone is UNMEASURED when no landed note gives its denominator. A planner change or a hold deletion is judged against numbers 5 and 6 as well as the first four. The planner takes about a minute, so a full run keeps its waiting figure in `<coord>/flow-numbers.json`, and
`--brief`, the one line the session probe prints (`flow : ...`), reads that file and prints its age. The lanes' health line (`lane_health.py`, DESIGN-landing-pipeline.md section 10) prints
numbers 5 and 6 by asking `kept_duplicates` (number 5 as the last full reading's, with its age) and `train_figures`, so it
and `--brief` read each of the two one way. Cases:
`scripts/selftests/orchestrator/flow_numbers/`.

**The id ratchet.** Each kb/Work id in the orchestrator's code is a rule restated where it is applied. The number of
distinct `PB<digits>` ids named anywhere under `scripts/orchestrator` only goes down: `id_ratchet.json` holds the count and
the self-test case `scripts/selftests/orchestrator/id_ratchet/` fails unless the tree names exactly that many. A change
that deletes citations lowers the file with `python scripts/orchestrator/id_ratchet.py --lower`. A rule is stated once, here or in a
design document, and the code that applies it cites no note.
