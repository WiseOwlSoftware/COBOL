## Entry 4229 — 2026-12-01 04:20 PST — The runner-drift family runs on one CI leg: one declaration, the dealer, the population check and the weights agree

kb/Work PB6591 decided and PB6592 built it. Merge-group run 46613831547 (the first with PB6582's 32 partitions) still took
24 minutes: `BothRunnersVerdictDriftTests_P*` was 12,858 of the Windows Conformance assembly's 18,008 test-seconds (71.4 %)
and 10,516 of Linux's 14,039 (74.9 %). The family checks that the in-process runner and `run.py` agree on every in-suite
test's verdict (PB3176), not the compiler's behaviour on a program, and the local gate already runs it on Windows at every
branch head, so the merge group now runs it on Linux only.

**The declaration.** `tests/_shared/one-leg-families.json` names each family once: the assembly key, the STEM of its
partition classes (`...BothRunnersVerdictDriftTests_P`, matching the stem and its index digits and nothing more, so a
partition added later is covered with no edit) and the leg. Two readers, one file: `tests/_shared/Gate/OneLegFamilies.cs`
(embedded in every test assembly by `tests/Directory.Build.props`, like the weights) and `scripts/one_leg_families.py`
(registered in `selftest_layout.py`). Both refuse a malformed declaration (not JSON, another schema, no families array, a
family missing its assembly, stem or leg, an unknown leg, a duplicate) and name the defect; there is no default.

**The dealer.** `TestWeights.Deal` and `GateShard.CasesOf` take the host's leg (`OneLegFamilies.HostLeg()`, from
`OperatingSystem`, refusing any other host) and the declaration; a class of a family declared for the other leg is dealt to
no shard and its weight is left out of the deal, so the remaining classes even out without it. Without
`WISEOWL_COBOL_SHARD` nothing changes (every class runs, the local gate). The three arms of the C# tests: the deal worked by
hand on both legs (`OneLeg_Deal_...`), every case in exactly one shard of its leg and the family on no Windows shard at
shard counts 1, 2 and 5 (`OneLeg_CasesOf_...`), and the stem match and the refusals.

**The population check.** `ci-gate` passes `--assembly A --leg OS` to `test_population.py check`. On the other leg the
family's listed cases leave the expectation (so they are not NEVER RAN), one that ran is `RAN ON THE WRONG LEG` (red,
named), and the verdict line counts the cases the leg exempted; on the declared leg the family is checked like every class
(one that did not run is NEVER RAN). A declared stem that matches no listed class is an error (a rename would otherwise
silently exempt nothing), as is a population the exemption empties. `shard_union_checks` now requires `--leg` in the
workflow's check, so dropping the flag is a named finding. The self-test arms: right on each leg, ran on the wrong leg,
never ran on its leg, no leg named (the local gate), a stale stem, another assembly's family, an unknown leg, an emptied
population.

**The weights.** `shard_weights.py generate` weighs the family on its own leg's observations only (the file is one, so the
Linux deal sees Linux seconds), and `report` leaves it out of the other leg's unweighted share. The spread was already per
OS. The committed weights were regenerated from the newest three merge groups, 46613831547, 46614763224 and 46616598935 (all at 32 partitions; the earlier file
carried the family at a hand-set 153.5 s a class against a measured 325 to 414 s), source line naming the family's leg.

**The shard arithmetic** (the trx of run 46613831547; a test host runs about 3.9 test-seconds per second: Conformance
sums/wall 3.69 to 3.97 over the 15 shards). Without the family Windows has 9,026 test-seconds (Unit 3,448, RepoDrift 415,
Characterization 13, Conformance 5,150); Linux has 17,142 (Unit 2,830, RepoDrift 264, Characterization 9, Conformance
14,039, the family 10,516). Per shard job the setup is about 280 s on Windows (checkout 21-40, toolchain 36-67, restore
26-34, build 102-146, upload) and about 210 s on Linux (build 103-149, checkout and toolchain about 53, INV-1-strong 42-67);
`changes` (49 s) and the Windows generate job (119 s) precede the Windows shards and `ci-gate` (21 s) follows. The deal of
the new weights simulated over each leg's observations (the committed weights, longest first, as `Deal` does):

| leg | shards | busiest shard's tests (s) | mean (s) | spread | estimated job (s) | estimated merge-group wall (s) |
|---|---|---|---|---|---|---|
| Windows | 6 | 423 | 395 | 1.07 | 703 | 892 |
| Windows | 7 | 360 | 338 | 1.06 | 640 | 829 |
| **Windows** | **8** | **312** | **296** | **1.05** | **592** | **781** |
| Linux | 10 | 469 | 444 | 1.06 | 679 | 789 |
| Linux | 11 | 436 | 403 | 1.08 | 646 | 756 |
| **Linux** | **12** | **392** | **370** | **1.06** | **602** | **712** |

Windows binds, because its fixed 168 s before the shards and 280 s inside them leave the tests 450 s for a 900 s wall; 7
shards leave under a minute with runner variance (the slowest of the seven Windows jobs was 1.12 x the mean), so Windows
goes 7 -> 8 and Linux 8 -> 12. Runner-seconds weighted by price (Windows twice Linux): before about 7 x 1,100 x 2 + 8 x 770
= 21,560, after about 8 x 592 x 2 + 12 x 602 = 16,696, a fall of 22 %. `ci_bounds.py --check` stays GREEN (the job limits
are 25 min). The Windows Conformance step falls from 417-766 s to about 110-215 s. The Linux Conformance step stays near
330 to 414 s because one partition of the family is a single serial xunit collection of that length at 32 partitions;
under 5 minutes needs 64 partitions of that family, which this change does not do.

**Not measured.** The merge-group wall after landing (PB6581's addendum records it); the estimates above come from one run's
trx and a simulated deal.

