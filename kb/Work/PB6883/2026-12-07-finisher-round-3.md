# PB6883 addendum 2026-12-07 (finisher round 3): the review's R2-1 and R2-2

Supersedes round 2's event design and its 74-rule list (`2026-12-07-finisher-round-2.md`).

## R2-1: a declarative is paired with the status that selected it

Round 2 wrote `use` when the hook selected a procedure, before `__RunUse`'s re-entrancy guard (§2023:14.9.49.4 GR2) could decline
it, and `classify` took any later `enter` at d + 1. Probe m10.cob at 2023: inside FA's USE procedure a READ of FA is 46 at depth 1;
FA's procedure is selected and declined (already active), the run DISPLAYs "AFTER 2ND READ 46", then an EC-SIZE declarative starts at
depth 2 and STOPs RUN, read `use-ends-run`.

**Mechanism.** The `use` event is gone. The hook invokes a selected procedure inside `CobolFile.UseSelected`'s scope (a public
`UseSelection` struct, ended by `UseSelection.End` in a `finally` (no `using`: an interface dispatch would reference `IDisposable::Dispose`, no catalogue entry): `RuntimeApi.FileUseSelected` wraps every case `UseTierEmitter` renders,
for `__IoCheck`, `__IoCheckEc` and `__RunGlobalUse`, and the EC-I-O tier of `__IoCheckEc`). The scope sets the run unit's
"selected by" file (`ExceptionEngine.SelectedBy`); `ExceptionEngine.EnterDeclarative` takes it, so `enter <depth> <file>` names the file whose status selected the
declarative, or `-`. A declined invocation enters nothing and its scope's end clears the selection, so no later declarative can carry
it. `classify`: a critical status on F at depth d is taken only when the NEXT event is `enter d+1 F`. The paths that select without
running: the GR2 guard (both `__RunUse` forms) and an `__EcDispatch` that finds no declarative; both now leave no `enter`.

Probe m10 rebuilt on this tree, under the trace: `status 46 1 1, enter 2 -, stop 2` reads `continues` ("46 on m10a.dat, and no USE
procedure that applies to it is executed"). Self-tests add the m10 shape and the same with another file's procedure entered: 8 cases, 41
expectations, PASS. `status_reads.py --record`, all four editions: 85 960 (none 932, use-ends-run 28), 2002 113, 2014 49, 2023 59; every
verdict compared with the round-2 record: 0 changed, 0 added, 0 gone.

**The two paths the reviewer named (no `enter` with the file, so they read `continues`: over-withdrawal only).** A WHEN of an
exception-checking PERFORM is no USE procedure (§2023:14.9.28.4 GR17 selects it; its ids open no declarative activation record), and the
reading's rule is about "any applicable USE AFTER STANDARD EXCEPTION procedure", so `continues` is the right reading, not an
approximation. Propagation to a caller's declarative (§2023:14.6.13.1.3 GR6) reaches the caller's `__EcDispatch` through an
EC-level propagation signal, not through the file's I-O hook; making it exact would carry the file across the program boundary into the
caller's dispatch. No portable test of any edition reads `continues` today (the four records above), so nothing is withdrawn by this,
and it is not done.

## R2-2: only a format phrase written twice is one construct

Round 2's dedupe applied to every gate per statement or entry, so `MOVE E (I * 1) TO E (J * 1)` at 85 drew one COBOL0900 where main draws
two. `ParseArm.Check` now dedupes only among the FORMAT PHRASES of one statement or entry (`ParseArm.PhraseOwnerOf`): the gated node is
a `...Phrase` or `...Clause` rule node, and between it and the nearest `...Statement` or `...Entry` node there is at most one node
with more than one child (the phrase list; single-child nodes are alternatives wrappers such as `dataDescriptionClause`). These are the
parsed arrays `ChoiceIndicators.AtMostOnce` counts. A subscript, a function call, a literal, a phrase nested in an operand, and a gate
fired from a statement's or entry's own visitor are each refused where they stand.

The gated rules the narrowed dedupe covers (the grammar sweep's repeatable rules that are phrases or clauses): raisingPhrase, alignedClause, anyLengthClause, applyCommitClause, basedClause, characterClassificationClause, classDefinitionClause, codeSetClause, constantRecordClause, dataRecordsClause, defaultRoundedClause, dynamicLengthClause, dynamicLengthStructureClause, externalClause, floatBinaryClause, formatClause, globalClause, groupUsageClause, labelRecordsClause, localeClause, memorySizeClause, multipleFileClause, occursClause, orderTableClause, organizationClause, paddingCharacterClause, pictureClause, programCollatingSequenceClause, propertyClause, recordClause, relativeKeyClause, reportCodeClause, reportColumnClause, reportLineClause, reportNextGroupClause, reportPageClause, reportPageSubclause, reportPresentWhenClause, reportSourceClause, reportSumClause, reportVaryingClause, rerunClause, sameAsClause, segmentLimitClause, selectWhenClause, sharingClause, symbolicCharactersClause, typeClause, typedefClause, usageClause, valueClause, valueOfClause.
The other 23 of round 2's 74 (addressIdentifier, concatenationExpression, functionCall, initializeCategoryName, initializeReplacingItem,
inlineMethodInvocation, invokeArgument, negatedAbbreviatedRelation, nonReceivableIdentifier, openFileSpec, performVarying,
performVaryingAfter, subscriptPart, usingParameter, repositoryEntry, reportGroupEntry, classDefinition, interfaceDefinition,
declarativeSection, sectionDefinition, reportLineOperand, reportSumGroup, xorOperator) are independent occurrences again, reported as on
main.

Tests at 85 (`ChoiceIndicatorsEditionGateTests`): `TwoSubscriptsOfOneMoveAt85_AreTwoRefusals` (two COBOL0900 at two positions),
`ADataDescriptionClauseAt85_IsOneCobol0900PerEntry` (GROUP-USAGE twice: one; ANY LENGTH twice: one; two entries: two) and
`TheRaisingPhraseAt85_IsOneCobol0879NamingItsEdition` (RAISING twice: one): 24 passed.
