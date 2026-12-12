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

**Not done (SPLIT at the turn cap):** PB3289, PB6316, PB6466, PB6273, PB6289, PB6319.
