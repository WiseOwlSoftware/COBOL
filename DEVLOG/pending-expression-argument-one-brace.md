## The activation-argument operand brace is one rule, and CobolOO's slice comments describe the parse (PB6437, PB6442)

Wave 20262246 group G, two R2 findings of the PB1754 architecture review on the OO grammar, both behaviour-neutral.

**PB6437 (unify).** Re-probed on this tree: `numericLiteralIsLeftOperand()` was written in exactly five places, the
four-alternative brace `addressIdentifier | {boolExprAhead()}? booleanExpression | {!numericLiteralIsLeftOperand()}? literal
| arithmeticExpression` in callArgument, callByContent, invokeArgument (BY CONTENT and keyword-less arms) and argument. The
order is load-bearing (PB46, PB1135), so every copy had to change together. It is now one rule, `expressionArgument`
(CobolExpressions.g4), that each of the four hosts references; the PB46 rationale (why `literal` precedes the expression, why
there is no `dataReference` arm, why the boolean arm is gated and why its over-reach is harmless) moved to that rule and the
three copies of it at the hosts became pointers. callByValue keeps its own boolean-free operand set in the opposite order on
purpose; evaluateSubject and functionArgument are different braces without the literal guard and were left alone.

The readers follow the new node. `ConditionBinder.ReduceArgument(ExpressionArgumentContext)` is the one reduction of the
brace (CallBinder's six reads, StorageClaimScan's three); `InvocationArg.OfInvokeArgument` reads the BY VALUE / BY REFERENCE
operands from invokeArgument and the others from its expressionArgument (the alternatives are exclusive); `OfInlineArgument`
reads the brace. In VersionConformancePass the four per-host boolean-operator gates (VisitCallArgument, VisitCallByContent,
VisitArgument and the gate half of VisitInvokeArgument) became one `VisitExpressionArgument`; VisitInvokeArgument keeps the
OMITTED check. The gate still fires before the operand's subtree is visited, so diagnostic order is unchanged.

Tests: `ExpressionArgumentDriftTests` (new) asserts the single definition, its order and two predicates, that no other rule
writes the guarded literal arm, and that the four hosts reference it. `CallArgumentFormatDriftTests` now reflects over
ExpressionArgumentContext (address-identifier printed by Format 1) and reads the reduction's body;
`InlineMethodInvocationOperandDriftTests` checks the five printed forms across argument and the brace;
`InvokeContentOperandChannelTests` reads the operand node through `expressionArgument()`.

**PB6442 (delete).** The classDefinition comment called FACTORY, INHERITS and ENVIRONMENT/REPOSITORY later slices and the
factoryParagraph comment called IMPLEMENTS unparsed; all are parsed. Both comments now describe the rules.

**Oracle.** `compare_oracle.py`: `=== ARCH-ORACLE: IDENTICAL — 24062 cases (baseline 6af535944400, new 34a10505c221-dirty) ===`
(the dirt was the kb notes). `compare_oracle.py --parse`: `=== PARSE-ORACLE: DIFFERENT — 993 of 24062 cases differ` with 993
TREES and 0 TOKENS; every one of the 993 new trees equals its baseline once each `expressionArgument` node is removed and its
subtree un-indented one level (a script over the two captures' blobs: "993 reduce ... 0 do not"), so the only change is the
new node.

**Self-review.** Architecture: one rule per brace, one reduction per rule, one gate per rule. Full code: every accessor that
compiled on the old contexts but would now silently return null was checked (InvokeArgumentContext still exposes
`literal()`, `arithmeticExpression()` and `addressIdentifier()` from its BY VALUE / BY REFERENCE arms; both readers of it
take the expressionArgument's as well). Performance: one more parse node per argument, no new allocation in the binder.
Duplication: the predicate pair now occurs once in the grammar.

Targeted tests: `Passed!  - Failed:     0, Passed: 43666, Skipped:     0, Total: 43666` (WiseOwl.Cobol.Tests.Unit).
Conformance subset (BooleanOperator, OoSpine, OoPorted, FormatOneVendorCallPermissive, ExternalRepositoryResolution): `Passed!  - Failed:     0, Passed:   172, Skipped:     0, Total:   172`.

The audit set found one consequence of PB6442: the removed "IMPLEMENTS is the INTERFACE-ID slice" sentence was the only mention of INTERFACE-ID near the `§2023:11.6.2` citation on the ooParameterName comment, so the citations audit read that citation as off-subject; the comment now names the paragraph each clause governs (`§2023:11.3.2 CLASS-ID / §2023:11.6.2 INTERFACE-ID`).
