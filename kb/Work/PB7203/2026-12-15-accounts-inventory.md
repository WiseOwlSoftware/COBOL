# PB7203 — accounts, quota, models, alerts and the job step: the inventory (build step 7)

DESIGN-pipeline.md 5.8 and 5.9 name one mechanism per duty. This addendum records every mechanism the tree held for
each duty when step 7 began (`origin/pipeline-redesign` at b7242a9831; found by grepping `scripts/` for owner, budget,
account_env, CLAUDE_CONFIG_DIR, model tier, alert, deadline and their callers) and what became of it.

## The owner of a branch or subject (L32, L33)

| Mechanism found | Disposition |
|---|---|
| `scripts/orchestrator/owner.py` `Accounts.owner` (report field, train members, ledger lane) | moved to `scripts/pipeline/owner.py`; every importer (jobs, land_lane, landing_driver, review_lane, train_lane, plan_wave, train, prune_worktrees, lane_health and 14 self-tests) imports `pipeline.owner`; `orchestrate.ps1 $LoopLane` calls the new path |
| no 1985 rule anywhere in code (only memory and CLAUDE.md prose) | built: `owner.work_1985`, applied first in `Accounts.owner` and in the note claim (`owner.claim`) and the subject claim (`owner.claim_subject`) |
| no subject claim; the note claim (`owner.py --claim`) wrote the dispatch ledger only | `pipeline claim <subject> --account --why` journals CLAIMED (`scripts/pipeline/cli.py`); the fold carries `account` and the claim releases the OWNER UNKNOWN hold |
| OWNER UNKNOWN as a survey state only (`owner.OWNER_UNKNOWN`) | the same name is the hold cause (`subject.OWNER_UNKNOWN`); `owner.ensure_owner_hold` journals the hold |

## The account's environment (S06 environment half, 5.9 "each account runs its own")

| Mechanism found | Disposition |
|---|---|
| `landing_driver.py` SESSION_VARS, SESSION_PREFIX, HOST_ENV_KEYS, `host_env`, `step_env`, `account_env`, `lane_account` | moved into `owner.py`; the driver, `lane_health.lane_grants` and the driver's self-test call them there |
| `start-session.ps1` sets CLAUDE_CONFIG_DIR for an interactive session | a session starter, not a pipeline job: declared in the owner drift test's `OTHER_WRITERS` |
| `orchestrate.ps1` sets CLAUDE_CONFIG_DIR for its runs | the retired loop's supervisor: declared in the drift test; deleted with the loop (section 10) |
| `jobs.run_job` inherited its starter's environment unchecked | `job_step.environment` checks it is the job's account's and drops every session variable (`owner.step_env`) |

## The quota decision (S04, L35)

| Mechanism found | Disposition |
|---|---|
| `landing_driver.QuotaRead`, `NO_GRANT`, `quota_decision`, the `Quota` type | moved to `scripts/pipeline/quota.py` (`QuotaRead`, `NO_GRANT`, `read`, `Reader`, `check`); every caller and test moved |
| `review_lane.budget_decision` (a second reader of `budget.current`) | deleted; the review lane calls `quota.check` |
| `budget.py` `GRANTS`, `grant_in_force`, `record_grant`, `current` | stay: the estimate and the grant record's one writer (L35's via) |
| `orchestrate.ps1`'s own budget hold and `-OverrideHold` | the retired loop's: deleted with it at section 10, not folded |
| no QUOTA hold of subjects; no journal of an account's transitions | built: `quota.ensure_holds`, called each driver cycle; `<coord>/pipeline/quota.jsonl` |

The design said "before every dispatch"; built, the decision is read once per account per cycle by the driver (and again
by the review lane before its starts). `budget.current` reads the whole telemetry sink, and a cycle's starts all happen
under that one reading: an account above the line observes, so its land tick runs no jobs step and lands nothing. The
design's table now says so.

## The model approval (new duties L37, L38)

| Mechanism found | Disposition |
|---|---|
| `coord.agent_model`, `coord.frontier_models` (`model_rules.json` routing) read the tier | read by `models.tier` and `models.frontier` |
| no approval record and no check: a frontier dispatch started on the agent definition's model unasked | built: `scripts/pipeline/models.py` (`approve`, `require`, `<coord>/model-approvals.jsonl`), checked in `job_step.admit` |

Section 6 had no duty for the model rule of 5.9; L37 (step `job`) and L38 (person, the owner) are added to it and to
`scripts/pipeline/duties.json` (44 step, 10 person).

## Alerts (S13, L34)

| Mechanism found | Disposition |
|---|---|
| `owner.alert_lane` (decided the addressee) and `land_lane.notify_account` (wrote the message) | one writer: `owner.alert_lane` writes; `notify_account` deleted |
| direct `mailbox.send` in jobs (park), review_lane (hold, stall), train_lane (notice), progress (stalls, unstarted), plan_wave (release), next_unit (stall question) | each calls `owner.alert_lane` |
| `orchestrate.ps1` `Send-Held` and the ledger publish ran `mailbox.py send` | call `owner.py --alert` |
| `mailbox.py send` from a session | a person's own message, not an alert: unchanged |

## The job step (S06, L18)

| Mechanism found | Disposition |
|---|---|
| `review_lane.claude_argv` (the agent's command) | moved to `job_step.claude_argv`; its callers in jobs.py and review_lane moved |
| `jobs.agent_argv` (a resume read `--session-id` back as `--resume`) | deleted; `job_step.resume_argv` opens a fresh session (the design's "fresh agent"; a session ended at its context cap has no room to resume) |
| `jobs.preamble` | moved to `job_step.preamble` |
| `jobs.STALLED` and the runner's inline deadline test | `job_step.STALLED`, `job_step.ended_by`; CONTEXT (`CONTEXT_CAP_TOKENS`, read from the stream-json log) added |
| no admission: a job of either account started under whichever account ran the lane | `job_step.admit` in `jobs.launch`: OWNER UNKNOWN, another account's job, an unapproved frontier tier are refused |
| `capacity.hold("agent")` defined, never called | the runner holds it for its agent's life |
| `worktree_lease` (L36) and `jobs.recover` (L18 resume) | unchanged: the lease and the resume driver stay where step 5 and the landing pipeline put them |

The context cap's value (160,000 tokens) is a seed, on the design's section 11 measurement list.
