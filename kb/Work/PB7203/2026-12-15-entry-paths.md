# Entry paths to main, 2026-12-01 .. 2026-12-15

Read-only. Data: `gh pr list --state merged --search "merged:>=2026-12-01" --limit 1000 --json number,headRefName,body,mergedAt`
-> `_prs.json` (580 PRs, 2026-12-01T00:08Z .. 2026-12-15T07:36Z); land-lane attempts `E:/COBOL-coord/land-lane/attempts/*.json`
(2,118 records; a PR is "lane" when an attempt names it); landing records `E:/COBOL-coord/landing-measurements.jsonl` (579 of
580 PRs have one). Classification: `_entry.txt`.

The owner's requirement: ONE pipeline path for every change.

## What reaches main

Every path ends in GitHub's merge queue: the ruleset blocks a direct push and an admin merge (DESIGN-test-build-ci.md
section 4.7; `enqueue.py` step 1 THE QUEUE GUARD, enqueue.py:1243-1246). The paths differ in who starts the landing, and
in which of review, train and gate they skip.

| # | Path | Code (file#function) | Skips | PRs 12-01..15 | What it exists for |
|---|---|---|---|---|---|
| 1 | **Land lane** -> `enqueue.py land` | `land_lane.py#launch :2173` -> `enqueue.py#land :1097` -> `#queue :517` | nothing | **210** (pre-cutover 200, post 10) | THE pipeline: a WAITING TO LAND branch (reviewed, trained or gated) |
| 2 | Train lane trains, through 1 | `train_lane.py#plan :480` / `#step :346` builds `train-<id>`; landed by path 1 | per-member gate (one gate for N) | 118 of the 210 (train branches through the lane) | share one gate, review and queue run among N fixes (enqueue.py 0b, :20-27) |
| 3 | **Hand `enqueue.py land <branch>`** | `enqueue.py#land :1097` run by a session | the lane's survey, its attempts and their collection | **370** (pre 355, post 15) | branches the lane "cannot reach" (workstream/references/landing.md:30-49): session work, notes, integrations, lane fixes |
| 4 | `--lane registrar|golden|clerk` | `enqueue.py :1251-1252` (UNREVIEWED_LANES :285) | **the branch review** (MANDATORY-PRACTICES I10) and the TRAIN WAITING refusal (0b) | **272 PRs landed with no review stamp** (landing record `review_clean` null): 267 hand, 5 lane | registrar notes, goldens, clerk lead filing, which "I10 does not review" |
| 5 | `--solo "<the owner's words>"` | `enqueue.py :1241` (`train.solo_refusal`) | the train | count UNVERIFIED (no record keeps the flag) | the owner's exemption from exit 18 TRAIN WAITING |
| 6 | `--fix-first "<cause>"` | `enqueue.py land` / `queue` | the train wait | 0 records with a non-empty `fix_first` (whether the field is written is UNVERIFIED) | a fix that must land before others (MAIN RED) |
| 7 | Inert change (notes and DEVLOG only) | `train.inert_change` (enqueue.py 0b, :25) | the train; its gate is the audits alone | included in 3/4 | notes branches |
| 8 | Raw `enqueue.py queue --title --body-file` | `enqueue.py#queue :517`, CLI `:2874` | the land lock, main merge, DEVLOG stamp, gate-record check, review | no caller but `land` (:1354) and the CLI; hand use UNVERIFIED | the low-level queue step, exposed as a verb |
| 9 | Hand integration branches `integration-*` | `landing_states.py` INTEGRATION_PREFIX :60; landed by path 3 with `--lane registrar` (acct1-resume.md) | **review of code** | 4 (integration-pipeline-3/4/5/6, all post-cutover) | carry several lane fixes as one landing while the lane itself is being repaired |
| 10 | Hand trains (`train.py build`, `release`, `bisect`) | `train.py` subcommands :1370-1385; `train_lane.py#hand_step :2124` | the train lane's plan | 25 train PRs landed by hand | account 1's hand loop before the driver; repair of a stuck train |
| 11 | Retired: the decide unit's LAND and the enqueue unit's clerk self-landing | `units/decide.md:20`; `units/enqueue.md:150-159` | — | 0 since 12-12 (loop stopped) | PARKED rows; lead notes |

Merged PRs by branch family and path:

| Family | Hand | Lane |
|---|---|---|
| `notes-*` | 129 | 1 |
| `pb*` (hand fix branches) | 92 | 18 |
| `acct1-*` | 46 | 4 |
| `train-*` | 25 | 118 |
| `worktree-wf_*` / `worktree-agent-*` | 23 | 23 |
| other | 44 | 39 |
| `integration-*` | 4 | 0 |
| `suite85-*` | 3 | 7 |
| `toolchain*` | 3 | 0 |
| wave-named | 1 | 0 |
| **total** | **370** | **210** |

After the cutover (2026-12-14T04:10Z .. 12-15T07:36Z): 10 lane, 15 hand. The 15 hand: integration-pipeline-3, -4, -5, -6,
pb-loud-report-name, pb-finisher-no-commit-dropped, pb-alert-addressee, pb7172, pb-lane-faults-1214, notes-examine-20261214,
pb7179, pb-lane-faults-1214b, pb7191, pb7192, notes-pb6886-examined. Most are lane fixes that could not wait for the lane.

## What each extra path exists for, and what one path would need

| Extra path | Why it exists | What the one path must absorb |
|---|---|---|
| 3 hand `enqueue.py land` | the lane only lands branches with a fix-lane report (rows of its survey); notes, session work and lane fixes have none | a lane row for every branch, report or not |
| 4 `--lane` (no review) | notes, goldens and clerk filings are not reviewed | a review class proportional to the diff (notes-only: a mechanical check) instead of an exemption flag |
| 5 `--solo` | a fix that must not wait for a train | train planning that takes priority as an input |
| 6 `--fix-first` | MAIN RED | MAIN RED already in train_lane (#main_red_stands :643); one mechanism suffices |
| 8 raw `queue` | the step below `land` | private to `land` |
| 9 integrations | landing lane fixes while the lane is broken (a bootstrap problem) | the pipeline must be able to land its own fix (a fix-first class for lane code) |
| 10 hand trains | the lane wedged | the lane's own recovery (PB7068: fix the lane, never hand-run it) |
| 11 retired units | PARKED rows, leads | a lane step for each (W05, L24 in duties.md) |

Two paths bypass the branch review for code: path 4 used for integrations (path 9), and `acct1-*`/`pb*` hand branches
landed with `--lane` (of the 272 unreviewed: notes 129, acct1 46, worktree 15, pb 8, decide 5, acct2 4, integration 4,
clerk 3, others; `_entry.txt`).
