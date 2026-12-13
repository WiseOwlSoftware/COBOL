## Wave 20262476 group A: ReportItemReferences, ClauseSubjectRules, DataItem.Root, IStatementLayer and the inline argument's undefined name

Five notes of the PB1754 R2 restructuring set and one under-rejection, on one branch.

**PB6672 (second half).** The report-item reference rules (ReportItemOperandRefused, SumCounterOperand85,
ReportEntryReferenceRefused, EntryDataNameRule1985) moved, text unchanged, out of ReportSectionBinder into
`Binding/ReportSection/ReportItemReferences.cs`, a ReportSectionPart that DataBinder holds as `ReportReferences`. Five
outside callers ask it there. ReportSectionDecompositionDriftTests: driver members 101 to 97, outside callers down to three.
Seven inventory witnesses were re-sited through record_verdicts batches; GAP unchanged.

**PB6805.** ClauseSubjectRules and EntrySectionWords moved into files of their own names, text unchanged. Six inventory witnesses
and three code reads were re-sited.

**PB6664.** Every climb to the record root asks `DataItem.Root`. The private copies (RecordLayout.RecordOf,
SortMergePhraseBinder.SortRootOf, RecordPlans.Root, FileRegistrationEmitter.Root and the inline loops in 21 files) are gone.
DataItemRootClimbDriftTests refuses the loop outside DataItem.cs and StorageClaimScan's parse-tree climb.

**PB6309.** The wrappers of one written statement (BoundSequence, BoundImplicitSeries, BoundReceiverBrackets,
BoundActivationSite, BoundEcChecked, BoundDebugTriggered) declare `IStatementLayer`. BoundReferences, DebugTriggerPlanner.Leaves,
EcNameSetBinder.StampActivators and EcWrap, and StatementRaiseDeclarations.DeclaredRaisableNames open a layer through it, so
there is no per-walk list of wrapper types. StatementLayerDriftTests holds every statement node that carries a statement to being a
layer or a listed owner of nested statements, each with its reason (26 owners). DESIGN-architecture-review §8.5 describes it.

**PB6379.** Re-probe: `SET R TO X :: "M" (NO-SUCH-NAME)` through a receiver of a formal parameter's type compiled clean, while
the INVOKE form drew COBOL1639. InvocationArg.OfInlineArgument now reduces a sole identifier into Ref (`SoleOperand.DataRef`),
as OfInvokeArgument does, so the expansion-deferred path resolves it. Now: COBOL1639 at 2002, 2014 and 2023. Golden
`8.4.3.4-Inline-method-invocation/pb6379-inline-argument-undefined-through-formal` (refused 2002/2014/2023, COBOL1639);
SR-8.4.3.4.3-3 gains it as a witness.

**Oracle.** `compare_oracle.py --base d491e69e3f`: 3 of 24756 cases differ, all three the ADDED PB6379 refusal; the four
restructurings are behavior-neutral.

**Tests.** Targeted unit runs: 179 passed, 0 failed (decomposition, readers, root climb, sort boundary, name tables);
179 passed, 0 failed (statement layers, receiver brackets, operand walk, EC, debug, raise declarations). code_reads --check
GREEN with 11 1985 reads owed a re-read (member text changed since their pin).

**Finish (wave 20262480 group B).** Merged origin/main: four inventory rows conflicted (main re-sited SumCounterFor and
ReportUnidentified while this branch re-sited ReportEntryReferenceRefused); each keeps both re-sites. The merged head's
preflight was RED on three classes, each fixed at its root: ImplicitStatementSeriesDriftTests still pinned the deleted
`case BoundImplicitSeries` arm of DeclaredRaisableNames, and now pins the IStatementLayer arm and BoundImplicitSeries'
`LayerStatements => Members`; ThrowArmRatchetDriftTests' pin moved with the report-entry UnreachableException arm
from ReportSectionBinder.cs to ReportSection/ReportItemReferences.cs; ten rows main added after the PB6805 re-site cited
ClauseSubjectRules.SignClauseElementaryDefect in DataBinder.ClausePlacement.cs, and record_verdicts batches re-site them
to Binding/ClauseSubjectRules.cs (2023: 2, 2002: 2, 1985: 6 retired and re-sited, GAP unchanged). PB6379 carries
`under_rejects: true`. The PB6379 golden ran: 3 of 3 WiseOwlRefusal results passed (2002, 2014, 2023).

**PB6316.** The sole-operand reduction is one member, `SoleOperand.Shape`, answering the closed `SoleShape` (function,
OO identifier, data reference, numeric literal, compound). The CALL argument's ExpressionOperand, the relation and
EVALUATE operand's ComparisonOperandOf and SetSenders.Classify switch on it exhaustively, and OoBindInvocationArg reads
its function and OO identifier arms from it. OoBinder.OoExtractBareReference (a span-text copy of SoleOperand.DataRef,
used only by the SET ladder) and CallBinder.IsSoleIdentifierExpression (a copy of SoleOperand.TemporaryIdentifier) are
deleted. What a sole data reference denotes stays the binder's (KeywordOmittedFunction, LiteralAliasOf,
ClassifyBareReference). SoleShapeDriftTests pins that each consumer asks the reduction and re-asks none of its probes.
Oracle `--base 08e154ef25`: IDENTICAL, 24759 cases. Unit (filtered over sole operands, SET, CALL, INVOKE, relation,
EVALUATE, throw arms, decomposition): 257 passed, 0 failed.

**Not done:** PB6319, PB6273, PB6289, PB6466, PB3289 (each note carries an addendum).
