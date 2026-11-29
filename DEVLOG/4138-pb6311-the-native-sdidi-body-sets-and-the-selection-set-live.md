## Entry 4138 — 2026-11-29 10:36 PST — PB6311: the native SDIDI body sets and the selection set live in IntrinsicCarrierRules, and the renderer and the lane prediction ask one selection set; PB6370: a non-zero-fill golden for the OPTIONS INITIALIZE alias INDEX, FLOAT and COMP arms; kb/Work PB6129: a campaign umbrella waits on its open members, so the planner stops dispatching PB2119 empty

### PB6311: the native SDIDI body sets and the selection set live in IntrinsicCarrierRules, and the renderer and the lane prediction ask one selection set

**Mechanism.** kb/Work PB6311 (R2 finding `bound-tree-2--duplication--f1#3`, cluster PB1754) found four intrinsic rule tables
(`NativeSdidiBodies`, `NativeSdidiBodiesWithExactResult`, `NativeSdidiBodiesWithWholeResult`, `Selections`) kept by
`FunctionValueLane` beside `IntrinsicCarrierRules`, the one bound-layer home of the carrier facts both layers read (kb/Work PB4370),
and keyed on the Roslyn runtime-method spelling.

**Re-read.** On main at 4c9dbe7e4b the keying half was already fixed: kb/Work PB2627 (02f7da79e5) rekeyed the four tables on the
catalog function name. The live half was the place and a duplicate. The tables still lived in `FunctionValueLane`, and the
selection set was written twice: as `FunctionValueLane.Selections` and as the `sig.Name is "MAX" or "MIN" or "ORD-MAX" or "ORD-MIN" or "MEDIAN"`
pattern in `IntrinsicRenderer.RenderNum`'s selection arm. Two copies of one rule, asked by the two layers that must agree.

**Fix.** The four sets move into `IntrinsicCarrierRules`, and `Selections` is renamed `SelectionFunctions`, the set
`SelectionNeedsExactLane` is asked about. `FunctionValueLane.Of`, `OnSdidiBody` and `HasNativeSdidiBody` read them there, and
`RenderNum`'s selection arm asks `IntrinsicCarrierRules.SelectionFunctions.Contains(sig.Name)`, so neither layer keeps its own copy.
Sibling sweep: `git grep '"MAX" or "MIN" or "ORD-MAX"\|"ORD-MIN" or "MEDIAN"\|"MAX", "MIN", "ORD-MAX", "ORD-MIN", "MEDIAN"' -- src` now
finds only the one set. `RenderNum`'s `"MAX" or "MIN"` headroom arm is a different rule over two functions and stays.

**Drift tests.** `IntrinsicCarrierRuleKeyDriftTests.Sets` lists the moved sets. Its reflection check over every
`IReadOnlySet<string>` field of `IntrinsicCarrierRules` now covers them, so the separate `FunctionValueLane` rows of
`EveryBackendFunctionKey_IsACatalogFunctionName` are gone. `FunctionValueLaneDriftTests` still derives the native-body sets from
`RenderDec`'s arms, and it now also holds every `SelectionFunctions` member inside `NativeSdidiBodies`. `BackendContract` classes the
moved sets as catalog words beside the other `IntrinsicCarrierRules` sets. The docs follow:
DESIGN-binder-bound-tree.md and INTRINSICS_DESIGN.md name the new home, and the PB6257 and PB6267 Sites name the moved members.

**Verdicts.** Build 0 warnings / 0 errors. Targeted unit tests (FunctionValueLane, IntrinsicCarrierRule, ExactCarrierBoundary,
ReceiverShapeReader, StandardArgumentRounding, NumericLane, IntrinsicRealArg, IntrinsicArgumentIntake): 52 passed, 0 failed.
RepoDrift architecture and BackendContract tests: 19 passed, 0 failed. `work.py check`: all well-formed. `semgrep/verify.py`: PASS,
with no rule count raised. The behavior-neutrality oracle: `=== ARCH-ORACLE: IDENTICAL — 23838 cases (baseline 4c9dbe7e4bc5, new aa2bbb497bc0-dirty) ===`.
No inventory row is involved (behavior-neutral restructuring).

### PB6370: a non-zero-fill golden for the OPTIONS INITIALIZE alias INDEX, FLOAT and COMP arms

The PB6259 alias golden filled with X"00", which equals the no-OPTIONS default, so it proved only that the program
compiles. Re-probe on this build: with fill X"01" the compiler is right for every arm. New case
`pb6370_options_initialize_alias_nonzero_fill` (14.6.2.3.2 GRL2.1, 11.9.10.4 GR5): the INDEX pair is read through
both names and a PIC X(8) image that must hold eight 0x01 bytes (an index data item compares only with an index item,
so no literal compare is legal); the FLOAT-LONG pair is positive and below 1.0E-300 (the binary64 pattern
0x0101010101010101 is about 7.7486E-304); the 9(4) and 9(9) COMP pairs read 0257 and 016843009 through both names.
A repeated byte keeps the expected values independent of byte order. Refused-below-2023 arm: already held by
pb152-options-initialize-below-2023, so none added. Targeted test: Conformance.trx, SuiteTest ... pb6370 outcome Passed
(1 passed, 0 failed); generate.py --check GREEN.

### kb/Work PB6129: a campaign umbrella waits on its open members, so the planner stops dispatching PB2119 empty

Wave 20262200 group D was the third group made of PB2119 alone, after waves 20262147 D and 20262172 C. PB2119 is the
Delete program's umbrella. It names no site, and its 99 open members are worked under `-Cluster PB2119`. The re-probe on
base 4c9dbe7e4b, `python scripts/spec/work.py next --cluster PB1754`, still listed PB2119 ready, waiting on nothing,
because `work.waiting_on` read only `blocked_by` and status holds.

**Fix.** Instead of returning empty a third time, the group fixed the root, PB6129. `waiting_on`, the one reading of
"blocked" (PB3389), now also holds a campaign's UMBRELLA on `cluster <id>: N open member(s)` while the campaign has open
members. The new helper `work.open_led` decides it. An umbrella is a lead whose own `cluster` list does not name itself,
so its own campaign never plans it. A lead that names itself (PB2108, PB3353, the planner fixture's PB901) is a working
member of its campaign and is never held. The first draft held it, and test_planner.py went RED (3 of 220 cases failed).
Two kinds of member never hold a lead, because each would deadlock. One is a member the lead blocks (PB5450 to PB5451).
The other is a sibling the lead's own `cluster` names (PB1320 and PB1321 each name the other). The first measurement
without the sibling rule found such mutual pairs. `DESIGN-orchestrator-loop.md`'s campaign Selection paragraph now
states the rule.

**Measured** (`E:\COBOL-coord\scratch\w20262200d\measure4.py`, `measure5.py`):

- `work.actionable` is unchanged at 53 notes, so the fix lane's population did not move.
- PB1754 loses one ready note, PB2119. The other changes are nested umbrellas inside old landed campaigns.
- The held-by graph has 0 cycles.
- `work.py blocked` went from 100 notes to 143.

**Tests.** `test_work.py` case 14 gained 4 expectations: umbrella, self-member lead, blocked member, siblings, nested
umbrellas, and ready after the last member lands. A planted wrong value turned the case RED, which proves it ran.
`self_tests.py --only` over test_work, test_next_unit, test_pack, test_planner, test_ledger_state and test_gen_ledger
printed `=== SELF-TESTS: GREEN — 6 ran in 96s`. `work.py check` printed `5446 work items, all well-formed`.

