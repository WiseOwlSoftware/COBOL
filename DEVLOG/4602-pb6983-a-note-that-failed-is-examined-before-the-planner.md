## Entry 4602 — 2026-12-09 18:53 PST — PB6983: a note that failed is examined before the planner retries it

The owner (2026-12-09): "You should never be retrying something 8 times before deciding something is wrong", then "one
failure should be diagnosed before retrying. Why wait for two?" PB6712 had been planned eight times before it landed:
a SPLIT, two trains RED on an unregenerated snapshot, a half landing, four rider placements on unrelated PB5580 groups
that only re-probed it, then the finish. The planner counted a note's reports only to route its group to Opus at two
(`routing.opus_when.failed_attempts_at_least`); nothing stopped the planning.

**The rule (kb/Work PB6983, a decision).** `groups.failed_attempts` counts the reports naming a note, as lead or rider,
that ended without landing its remaining work: a landed half counts, and a report still on its way to main
(`going_on`: IN FLIGHT, a gate running, or finished on an unlanded branch awaiting its train, review or landing) does
not, so a review finisher answering FINDINGS is no retry; nor is a NOT STARTED report (`progress.answer_orphans`:
a dispatch whose runner died before it began attempted nothing). At `wave.examine_after_failed_attempts` (1) a note whose failed attempts exceed its newest
examination is planned in no arm. The one place is `plan_held`'s `examine_wait`, over the leads every arm plans from:
fresh clusters, half notes, finishers and riders, unlanded-branch notes and absorbed groups all read `taken`, and a
branch unit carrying a stopped note waits whole. The examination is a plain line `examined_attempts: N` (optionally
`retry_model:`) in the note or an addendum (`clusters.examination`; addenda carry no frontmatter, PB5110). The plan
prints each stopped note's `examine:` reason and an `EXAMINE` line for the attended session.

**One routing mechanism.** `failed_attempts_at_least` is removed: a retry follows a diagnosis, so the diagnosis's
`retry_model` raises a group's model (cheapest first in `routing.allowed`); the design routing stays. A `retry_model`
outside `routing.allowed` holds the note, naming the value.

**Tests.** `test_planner.py` case 238 proves the hold at the live count in the finisher, cluster, half and rider arms
and for a branch unit's sibling, with awaiting landing untouched; case 239 proves an addendum re-admits the note on its
`retry_model`, one more failure stops it again, an IN FLIGHT report is no attempt, and a bad `retry_model` holds it.
The fixture world plans at a count of 99, as it does for `links_per_chain`. The fix-lane golden
`scripts/orchestrator/testdata/plan_wave_default.json` was re-recorded on purpose: group H (PB10, two reports) is now
Sonnet by default, no longer Opus by its attempt count.

**Docs.** `DESIGN-orchestrator-loop.md` section 9 items 5 and 10, `plan_wave.py`'s module docstring, `model_rules.json`
(`routing._why`, `wave.examine_after_failed_attempts` and its source) and MANDATORY-PRACTICES P1.

