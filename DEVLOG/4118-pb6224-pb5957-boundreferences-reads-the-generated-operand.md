## Entry 4118 — 2026-11-28 18:24 PST — PB6224/PB5957: BoundReferences reads the generated operand walk; its reflection walk is deleted; The census has no excluded role: a project outside census and reader is refused (PB2683)

### PB6224/PB5957: BoundReferences reads the generated operand walk; its reflection walk is deleted

**What.** `BoundVisitorGenerator` emits a third structural walk beside `StatementChildren`, `OwnValueParts` and `ValueChildren`:
`BoundOperandWalk.Members`, the state of every node of the operand model, handed one value at a time to a policy with the type its
position declares. The model is the bound namespace plus the kinds of the bases marked with the new generated `[OperandModel]`
attribute (`Place`, `AccessPath`, `AccessSegment`, `Position`, `WindowCoding`, `AllCount`, `OffsetTerm`), and the walked types are
those reachable from the `[BoundNode]` roots and those bases (269 types, 220 with state to hand over). Tuples and lists are entered by
declared type through the generator's one shape rule (`Members`, `Unwrap`, `TryListElement`); a field that cannot be read but can
hold a model value, or a collection of another shape, is an `#error`. `BoundReferences` keeps its reference policy and loses
`Enters`, `FieldsOf`, the `ITuple` and `IEnumerable` arms and every use of reflection; `DebugTriggerPlanner.PlanInto` asks the new
`BoundReferences.OfOperands` for an INTO phrase's receivers.

**Why.** Two structural walks answered which operands a bound node holds, with different entry rules (kb/Work PB6224, an R2 finding);
DESIGN-architecture-review section 8.5 makes the structural walk the generator's. PB5957's premise (the walk does not enter a value
tuple) had already been overtaken; the SET condition-name's conditional variable stays out of the reach by the implicit-operand
policy (PB5296), so the pairing test keeps asking the links, and the comments now say why.

**Proof.** The generator's earlier outputs are byte-identical (the emitted `BoundVisitors.g.cs` diffed before and after). New
`BoundOperandWalkDriftTests` (4 facts) hold the generated walk to the runtime's own field names and order, read flags and reachable
types. The section 4 oracle (`python scripts/arch/compare_oracle.py`, base 160c4134d602), at the code head 61829ca8ad39: `=== ARCH-ORACLE: IDENTICAL — 23782 cases (baseline 160c4134d602, new 61829ca8ad39) ===`. The first run differed in one case (`suite/85/pb4810-debug-explicit-references`: a USE FOR DEBUGGING fire for X OF G2 after MOVE CORRESPONDING), because `BoundCorresponding.ImplicitOperands` names its pair lists whole; the walk now offers each held list to the policy before its elements (`IBoundMemberVisitor.Enters`).

### The census has no excluded role: a project outside census and reader is refused (PB2683)

The architecture census's scope rule (`scripts/arch/census.py`, THE SCOPE RULE) had a third role, `excluded`, for the
legacy `Legacy.*` engine, justified as "leaving it out changes no number about the product". That was false for
reachability: census `79a4b6c58` counted members as used whose only callers were legacy (PB2194 found 187 dead
`DiagnosticDescriptors` members where that census named 46). Re-probe: `git grep -n "Descriptors.CBL0901" 79a4b6c58`
still shows the legacy-only caller; the current solution has no `Legacy.*` project, so the arm partitioned nothing.

Fix: the arm is deleted from the script (`LEGACY_PREFIX`, the `excluded` key of `scope_of`) and from the Roslyn host
(`CensusScope.Excluded`, `LoadedSolution.ExcludedRole` and its skip, the `OriginOf` comment). A project in neither role
is now refused like any unclassified project. A new self-test arm plants `Legacy.Compiler` and requires the refusal,
and `ArchCensusDriftTests` holds the arm by name.

The note's other item, re-measuring open Delete notes pinned to `79a4b6c58`, found none: every pinned Delete note is
landed or retired, and the open Delete notes (PB2290, PB6305, PB6344, PB6396) cite no ids from that census.

Self-review: the sibling sweep (`git grep -n -i "excluded\|LEGACY_PREFIX"` over scripts, tools/ArchCensus and tests)
found no other reader of the scope's `excluded` key; `member_index.py` calls `walk_scope` and reads only census and
readers. The older records' `"excluded": []` stay as frozen evidence.

Tests: `census.py --self-test` PASS (31 arms); `ArchCensus --self-test` PASS (5 arms); `ArchCensusDriftTests` Passed 5,
Failed 0; `self_tests.py --only scripts/arch/census.py` and `--only scripts/arch/member_index.py` GREEN.

