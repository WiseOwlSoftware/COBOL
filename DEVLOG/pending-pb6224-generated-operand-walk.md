## PB6224/PB5957: BoundReferences reads the generated operand walk; its reflection walk is deleted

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
