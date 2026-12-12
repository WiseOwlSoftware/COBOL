## An OO method's body and the report writer's selectors and members as emit-tree nodes (PB7003 landed, PB6978 half)

Wave 20262472 group A. The branch carries PB6975's branch (merged, its own entry beside this one) and continues the
emit-tree conversion of `__Activate`'s neighbours.

**PB7003, an OO method's body.** `OoEmitter.EmitMethod` wrote the whole activation of a METHOD as text. It is now one
`Block` of the OO statements family: the `ActivationStack.RequireForMethod` guard, the EXTERNAL description check
(`MethodExternalCheck`, a `MethodGroup` of the unit's `__DescribeExternals` handed to `ExternalStore.DescribeAtMethodActivation`),
the `__ms` module-stack local and its `Push`, then a try/finally whose body holds the method's storage, the USE machinery
and the dispatcher, the `__ckM` checking baseline, the nonfatal selector's `InstallSelector`, and the `__MDispatch` run
inside a try with the `MethodReturn` catch and, when parameters copy out, the `SortTerminationSignal` filter catch, and
whose finally restores the pointers and pops the stack. Runs that belong to other families (the ptr seeds, the storage
classification, the dispatcher, the copy-out and the return) stay text runs placed between the nodes. `RuntimeApi` loses
`ModuleStack`, `MethodActivationResources` and three `Access` entries no caller kept. Re-probe: the `--conversion` oracle
against a clean capture of the base (8fa5e685111b, 24752 cases): 413 cases moved their tree or C# text, Roslyn IL and
diagnostics identical, twice. `CheckingScopeDriftTests` and `MethodSelectionScopeDriftTests` now anchor on the node forms (the
explicit `INonfatalSelector` conversion and the `global::`-qualified `NonfatalSelectorFn.None` are how the printer writes them).

**PB6978, the report writer's program-class members (the selectors and the members; the construction stays open).**
`EmitBeforeReportingSelectors` returns a program's §2023:14.9.49.4 GR4 selectors as member nodes: the cached delegate field
and a `MethodDecl` whose body `SelectorBody` builds once for both arms, a `Switch` over the groups that runs each qualifying
declarative through `RunUseNode` (a non-GLOBAL one under `!__globalOnly`), then GR4 b's `__outer` call or `return false`.
An OO method's selectors are the same nodes, handed to its text through `LocalSelectorText` doors, since no node declares a
local function. `EmitReportMembers` returns the engine fields and the NumProfile statics as `FieldDecl`s, and each presence probe
and compose method is a run its own emitter opens and closes. `EmitSelectors` and `EmitReportMembers` leave the hatch ratchet.
`EmitReportConstruction` is still text: its delegates carry the CALL boundary's string-carrier pair and the ADD machinery,
which have no node twins (kb/Work/PB6978/2026-12-12-half-landed-w20262472a.md). Oracle over the OO statements, report writer
and REPORT SECTION families with PB7003 included: 1215 of 24752 cases moved, Roslyn IL and diagnostics identical.
`GlobalReportScopeTests` follows the printer's layout of a switch section (a braced block, the GR4 comment on its own line,
the receiver-qualified `this.__RunUse`).

**Self-review.** Architecture: one selector body for both arms; no C# text in a node beyond the named runs. Code: the GR4 a)/b)
walk and the non-GLOBAL guard read as the rule. Performance: emit-time only. Duplication: the old text `EmitSelectors` is
deleted, not kept beside the nodes.

**Tests.** EmittedCSharpSnapshotTests 14/14 (no re-record); Unit drift, report, OO and method filter 32163/32166 before the
`GlobalReportScopeTests` update, then that class 29/29; the activation and text-asserting unit classes 144/144;
ReportWriterConformanceTests 25/25; RepoDrift 343/343; the hatch ratchet 2/2; inventory drift 22/22; code reads GREEN.

**Code reads.** The gate's CODE READ LANDING audit owed a re-read of the three 1985 reads whose code-location named
`EmitSelectors` (1985-FMT-X.5.6.2, 1985-SR-X.5.6.3-1, 1985-GR-X.5.6.4-1). Their probes and refutations, re-run at `--std 85` on
this build, print what they recorded; `code_reads.py import --replace` re-sites them at `SelectorBody` (3 confirmed), and a
stale `ReportWriter.cs#RunBeforeReporting` site now names `ReportGroupPresentation.cs`. The reader and the refuter were one
agent here (a workflow implementer has no subagent), so the re-read leans on the conversion oracle's identical IL.
