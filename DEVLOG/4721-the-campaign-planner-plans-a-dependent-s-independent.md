## Entry 4721 — 2026-12-12 16:07 PST — The campaign planner plans a dependent's independent blockers apart

The dry plan of campaign PB3160 put nine independent 1985 suite notes (PB7024, PB7025, PB7026 and the content slices) into
one group, one agent for eleven notes. Three causes stacked. The slices declared whole case folders, the points folder and
both derived records as sites, so file-grain clustering joined them to the residue and the points measure; each now
declares only the crosswalk files of its few unenumerated sites. PB4690 (S11) had no blocker on the 85 content, so it read
ready beside the slices; its `blocked_by` now names PB7024 and PB7028 to PB7035. The third cause was in the planner:
`clusters.campaign_clusters` merged the clusters holding one dependent's blockers when they shared a depth and fit the
cap, so a dependent waiting on many independent notes collapsed them into one group to save the dependent one wave. That
contradicted the rule that a shared file decides nothing and only a shared member makes one change.

The merge loop is deleted. Blockers that share no member stay their own groups, and plan() already holds a dependent whose
blockers sit in different groups for a later wave, with the reason "its blockers are in different successor chains". The
`campaign_clusters` docstring and DESIGN-orchestrator-loop.md state the new rule.

Tests: case 243 in the plan_wave self-test replays three independent notes at one depth plus a dependent waiting on all
three; on the old code it planned one group of three and the dependent did not wait, and it now plans three groups and the
dependent waits with its reason. Case 078 pinned the merge (PB901 and PB902 in one group, PB904 following it); it now pins
two groups and PB904 waiting.

Measured on the live tree, `plan_wave.py --cluster PB3160 --from-budget --dry-run`: before the change, with the note edits
applied, `3 groups` with eleven notes in group A; after, `8 groups` (the `max_groups` cap) with PB7030, PB7033, PB7035,
PB7028 and PB7029 each alone, PB7031, PB7032 and PB7034 next in line, and PB4690 waiting on its blockers.

The slices' method now batches validation (design section 8, Stage 3). A test's expected output is still derived from the text
before anything runs, as part of writing it. The runs on both compilers, the recorded coverage and verdicts and the refuter are
done twice per slice: once over its first ten or so tests, to catch an error that would otherwise be copied through its clause
family, and once over the rest. The 85 tests depend on no compiler change in flight, so validating them one at a time bought nothing.

