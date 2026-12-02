# PB6673, 2026-12-02: this note is step 3 of the ReportSectionBinder decomposition

The design is DESIGN-architecture-review §8.3 (12). This file stands beside the note (CLAUDE.md rule 8); the note's body is
unchanged. **Step 3 of 14; blocked by PB6672 (step 2).** The note's frontmatter `blocked_by: []` predates the design; the
dispatcher reads this addendum's blocker. It is a leaf (it touches two private statics of the binder and two copies elsewhere),
and it comes before the operand binder is extracted (step 9, PB6699) so that type is carved with one classifier, not two.

The note's Target stands as written. What the design adds:

- **Wave kind:** unify.
- **Sites** (read at main 53149179a4, 2026-12-02):
  - `src/WiseOwl.Cobol.Compiler/Binding/ReportSectionBinder.cs:3199-3268` (`ReportSectionBinder.BareReferenceOf`, `ReportSectionBinder.IsParenthesized`, `ReportSectionBinder.ScreenSourceOperandParens`, `ReportSectionBinder.IdentifierOperandOf`)
  - `src/WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/SetIndexBinder.cs:207-230` (`SetIndexBinder.Cobol85AmountRefusal`)
  - `src/WiseOwl.Cobol.Compiler/Binding/Validation/SearchAllFormat2Rules.cs:542-565` (`SearchAllFormat2Rules.SoleDataReference`)
  - `tests/WiseOwl.Cobol.Tests.Unit/ReportValueOperandDriftTests.cs:85-98` (`ReportValueOperandDriftTests`: the one-classifier assertion)
- **Behaviour-neutral how:** `SoleOperand.Primary` descends while each node has one child; the hand walk refuses an `addOp`, a
  `mulOp`, a `POWER` or a second operand at each tier, which is the same condition on this grammar (an operator is a second
  child), and a signed operand (`unaryExpression : addOp unaryExpression`) has two children, which both refuse. The paren test
  stays the primary's `LPAREN` (the grouping parenthesis, never `FNARG_LPAREN`). Each of the four sites is edited where it stands
  and none moves, so no stored 1985 read is touched (none names `BareReferenceOf` or `IsParenthesized`); the two inventory rows
  that cite them re-site to `SoleOperand` with `record_verdicts`.
- **Pinning test:** `ReportValueOperandDriftTests`: the classifier of a value-clause operand is `SoleOperand`'s (the assertion
  that names `BareReferenceOf`'s one file becomes one that no file of the compiler but `SoleOperand.cs` walks `additiveExpression`
  down to `unaryExpression` tier by tier, seen red on a planted copy).
- **Oracle requirement:** `python scripts/arch/compare_oracle.py` prints `ARCH-ORACLE: IDENTICAL` against the wave's base: the
  emitted C# byte-identical and the diagnostics identical in content and order; §2023:13.18.53.3 SR7's screen ("each operand shall
  be enclosed in parentheses") and the SOURCE and SUM SR4/SR5 forms are the cases that prove it. A difference is a `kind: defect`
  lead for the fix lane, never part of the wave.
