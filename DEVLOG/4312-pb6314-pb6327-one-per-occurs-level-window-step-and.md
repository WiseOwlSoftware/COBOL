## Entry 4312 — 2026-12-03 02:21 PST — PB6314, PB6327: one per-OCCURS-level window step, and CORRESPONDING walks the group cursor

Two R2 findings of the PB1754 review, one root: the Tier-B window layout law was written in three places.

**PB6314.** `PlaceBuilder.WindowScopeOf` (a resolved reference) and `ViewCursor.Indexed` / `ElementCell` / `Ordinal` (the group
walk of INITIALIZE, VALIDATE, the group MOVE and the strong-group comparison) each built the element cell of a dynamic-capacity
level and each appended a byte, a BIT and a component-ordinal term for a fixed level; they had already drifted (the builder's
terms carried the subscript bound, the cursor's none). Re-probe on this tree: the two copies stood as the note says. The fix is
`WindowScope` in `Binding/Model`: `Cross(level, index, bound)` is the one step (the bound an explicit argument), `TableIn` the
one cell component of a dynamic table, `OrdinalOf` the one ordinal law (with the cursor's entry displacement), `ViewOf` the one
step to a window. The builder folds `Cross`; the cursor holds a `WindowScope` and applies `Cross` once per `Indexed`. A
dynamic-capacity level in a scope with no cell is now a thrown invariant in the cursor, where it used to fall into the fixed
arm: §2023:13.18.44.3 SR17 refuses the shape (probe: COBOL1698). Oracle: `=== ARCH-ORACLE: IDENTICAL — 24095 cases ===`.

**PB6327.** `CorrespondingBinder.CorrAccess` was a private cursor with its own copy of the view re-anchor law. It is replaced by
`CorrOperand`, which keeps only CORRESPONDING's own decision (identify the group once at statement start through a hoisted
anchor, or per pair at 1985 MOVE) and walks each pair from a `PlaceCursor` anchor: `ViewCursor.Over(v) with { Base = anchor }`
for a view group, a `MemberPlace` rooted at the anchor local for a member group. The oracle shows 6 of 24095 cases differ, each
listed and output-irrelevant: the view pair's offset `L + (c − e)` instead of `L − e + c`, and one 1985 pair whose receiving
window became the constant 0 taking the direct store form. All six run green. Three inventory rows' `#CorrAccess` witness was
re-sited to `#CorrOperand` by `record_verdicts` batches (GAP unchanged: 2023 0 → 0, 1985 0 → 0, 2002 1020 → 1020).

**Goldens.** None: both notes are behaviour-neutral restructurings. `WindowLevelStepDriftTests` pins the step's answers, that no
compiler source but `WindowScope.cs` builds an `OffsetTerm`, and that no walker but the step composes a Tier-B window (FUNCTION
LENGTH's slot composer exempted with its reason).

**Self-review.** Architecture: the layout law lives in the model, the cursor and CORRESPONDING read it. Full code: each arm checked
against the old expression trees (the oracle agrees). Performance: the builder's per-level steps now allocate immutable lists, as
the cursor's always did; no hot path. Duplication: the sibling sweep (`new OffsetTerm(`, `RedefViewPlace.For(`,
`CellTableSegment.Of(`) found one more walker, FUNCTION LENGTH's variable-length composer (`IntrinsicBinder`), reported as a lead.

**Targeted tests.** Unit: `Passed! - Failed: 0, Passed: 89`; RepoDrift: `Passed! - Failed: 0, Passed: 47`; Conformance
(CORRESPONDING, NC209A and the six differing cases): `Passed! - Failed: 0, Passed: 156`.

