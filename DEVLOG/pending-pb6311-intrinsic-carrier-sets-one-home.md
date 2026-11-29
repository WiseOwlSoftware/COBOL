## PB6311: the native SDIDI body sets and the selection set live in IntrinsicCarrierRules, and the renderer and the lane prediction ask one selection set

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
