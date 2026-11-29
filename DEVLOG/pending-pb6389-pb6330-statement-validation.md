## PB6389, PB6330: the multiple-file-reel message names the organization, and the boolean relation's Format 2 rules have one home

**PB6389 (the OPEN multiple file reel message).** Re-probed at `--std 85` on this tree: a MULTIPLE FILE TAPE clause naming a sequential
and a relative file, then `OPEN INPUT` of the sequential one, drew `COBOL6816: ... with 'REL-F', whose organization is
System.Func`2[WiseOwl.Cobol.Editions.EditionInfo,System.String]; ...` (§1985:VII.4.3.4 GR20d). `StatementValidation.CheckOpenModeForFile`
spliced the method group `member.OrganizationFace` where the call `member.OrganizationFace(data.Edition.Edition)` was meant; since C# 10
a one-candidate method group has a natural delegate type, so nothing warned. The fix calls the face with the edition in force. The
sibling sweep is now a build error: `InterpolatedMethodGroupAnalyzer` (WOCA0005) refuses a method group spliced into a string, in an
interpolation hole or as a string concatenation's operand, over the real compilation of every `src/` project. The solution builds 0/0
with it, so no other site exists; with the fix reverted it reports StatementValidation.cs(2099,70), the one. Golden:
`cases/VII.4.3@1985-OPEN-STATEMENT/pb6389-multiple-file-reel-relative-member-85`, refused at 85 with the message text pinned
("whose organization is RELATIVE").

**PB6330 (the §2023:8.8.4.2.2 Format 2 rules written twice).** Re-probed at `--std 2023`: `IF (B1 B-AND B2) > B3` drew COBOL1511 and
COBOL5995 for one fault, and `IF (B1 B-AND B2) = N` (N numeric) drew both again. `ConditionBinder.BindPrimaryBoolean` carried a copy of
the rules with its own classifier (`BoolValued`), and then reached the one relation checkpoint, `StatementValidation.CheckRelationalOperands`,
through `WrittenRelational`. The copy is gone; each program now draws COBOL5995 alone. `BoolValued` is deleted, and the binder's one
remaining question, `IsBooleanClassOperand` (the §2023:8.8.4.12.3 SR1 seed), is asked of `IntrinsicResultType.OperandCategory`. That
reader knows a boolean-result function, which `BoolValued` did not. Measured on the old ConditionBinder: `IF FUNCTION BOOLEAN-OF-INTEGER(1, 1)
= FUNCTION BOOLEAN-OF-INTEGER(0, 1) OR = ...` compiled and printed T. Now it is refused, COBOL2723, as SR1 requires ("Relation-condition-1
shall not be a boolean relation condition"; §2023:8.8.4.2.1 makes a relation of class-boolean operands a boolean one). Golden:
`cases/8.8.4.12-Abbreviated-combined-relation-conditions/pb6330-abbrev-after-boolean-function-relation`, refused at 2002, 2014 and 2023;
SR-8.8.4.12.3-1 (CONFORMS) gains it as a witness through a record_verdicts batch (GAP 1 → 1). `BooleanOperatorTests` now requires one
COBOL5995 and no COBOL1511 for the ordering and the non-boolean-operand forms. Comments that named the band's code as COBOL0844 (an
arithmetic-operand code) now say COBOL5995, and docs/CONDITIONS_EXCEPTIONS_DESIGN.md says the band is written only at the checkpoint.

**Targeted tests.** Unit (the analyzer tests, EditionCiteSlotAnalyzerTests, SoleBooleanOperand, OneRelation, EvaluateBooleanExpressionOperand,
FigurativeOperandClassifier drift tests): Passed 50 of 50. Conformance (BooleanOperatorTests, EvaluateObjectOperandFaultTests, RelationLiteralOperandTests and the
suite rows matching pb6389, bool or VII_4_3): Passed 677 of 677, the three added rows Passed in Conformance.trx.
