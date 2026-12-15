# PB7203 — attribution by probe only (build step 6, milestone d)

The repeated-work addendum (`2026-12-15-repeated-work.md`, A.1) measured 51 whole-population subset gates, 23.6
gate-hours, spent on attribution since 2026-12-01, with 43 members named and no control at the base. The keys-measured
addendum (`2026-12-15-keys-measured.md`, D) put the same trains at about 84 probes, 4.2 hours. This addendum records
what replaced the bisection (DESIGN-pipeline.md 5.2, "Attribution never re-runs the population"; DESIGN-landing-pipeline.md
section 4) and the decisions taken in building it.

## The operator's decision, as built

A red no probe reproduces (it passes at the base and with each member alone) is UNJUDGED and observed once more at the
train's own head (`train.HEAD`: the built head, every member merged).

- Passing there: a flake. The lane files a kb/Work defect for each case (`train_lane.file_flake`) on its branch
  `flake-<train>`, with its DEVLOG entry and a READY report; the `flake` event names the notes. Nobody is named and the
  members ride the next train.
- Red there again, no member reproducing it: the combination's. The train is split (`train_lane.split_next`): each
  member rides a train of one in turn on the current `origin/main`, nobody turned back.

## Decisions taken in the build

1. **Step 0 stays.** A red whose finding line names a path one member changes (a generator's `REFUSED <path>`) names
   that member with no probe of the base. The line is the evidence: no other tree can produce a refusal of a case only
   that member adds. It is the one naming without a base probe, kept on purpose and stated in DESIGN-pipeline.md 5.2.
2. **Twice unobserved is a red (rule 2).** A check two probes at the base could not observe is MAIN RED; two at the head,
   a red again (the combination's, or the member's in a train of one).
3. **A red naming no check** (UNJUDGED TWICE of a host, a leg) has nothing a probe can ask: a train of one names its
   member (its gate is that member's own validation), a longer train is split. This replaces the base's
   whole-population control, the last place the bisection paid whole gates.
4. **A train of one red again at its head names its member**: its tree failed twice against the base's pass.
5. **The recurring flake.** A later train failing only checks an earlier train journaled `flake` is not searched while no
   open defect names each; the lane files the defect again (a closed defect whose case recurs is a new defect), and the
   planner is no longer held for it.
6. **What stays of the retired search.** `lane_measure.py` and `flow_numbers.py` keep reading the retired
   `history.jsonl`'s `bisect` records and `-b<k>` logs: they are the measured basis of this decision. `lane_replay.py
   recorded` reads a measurement's `bisect_subsets` as the "before" figure. `model_rules.json`'s quoted owner text and
   `duties-before.json` (the inventory before the redesign) are records and stay as written.

## Replayed (`scripts/orchestrator/testdata/lane_replay/`)

| Incident | Before | After |
|---|---|---|
| `bisection-re-expressed-as-probes-20261204T045640Z.json` | 2 subset gates (42 + 37 min), d3a-2 named with no control | 5 probes (base, 4 members), d3a-2 named, 0 gates; the other three GREEN on the remainder |
| `main-red-blamed-a-member-20261129T031339Z.json` | 1 subset gate named a member for main's red | 1 probe of the base, MAIN RED, nobody named |
| `flake-filed-not-retried.json` | (planted) | 4 probes (base, 2 members, head), the defect filed, the members GREEN on the next train |
| `combination-split.json` | (planted) | 5 probes, split, each member GREEN alone, nobody turned back |
| `hang-twice-in-one-test-20261208T121621Z.json` | the base's gate and 2 halves | split, no gate, no probe; d75-1 alone named by 2 probes |
| `host-died-twice-20261129T182540Z.json` | the base's gate (1 attribution gate) | its one member named, no gate |
