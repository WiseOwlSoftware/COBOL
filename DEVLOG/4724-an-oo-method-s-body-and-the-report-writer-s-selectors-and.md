## Entry 4724 — 2026-12-12 17:42 PST — An OO method's body and the report writer's selectors and members as emit-tree nodes (PB7003 landed, PB6978 half); PB6878, PB6894: the MOVE receivers of a run-time width, and a slice over a group, as emit-tree nodes

### An OO method's body and the report writer's selectors and members as emit-tree nodes (PB7003 landed, PB6978 half)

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

### PB6878, PB6894: the MOVE receivers of a run-time width, and a slice over a group, as emit-tree nodes

Wave 20262475 B took the two retries the 2026-12-12 examinations asked for, one root: places whose width exists only at execution.

**Re-probe** (base 6a105bdb6c, Debug build 0 warnings 0 errors). A group MOVE into a national or usage-bit slice, into a dynamic-length item or into an
ANY LENGTH item, an elementary MOVE into the last two, and any store into a slice of a group (an alphanumeric group's image, a national group's positions)
all kept `MoveEmitter`'s text: `ReceivingStore.IsCharacterSlice`, `IsStorageArea` and `AlphanumericMove.IsReceiver` refused the receivers, and
`PlaceTree.Read`/`Write` refused every `GroupImagePlace`, `BitImagePlace` and `NatImagePlace` by its decorator arm.

**The mechanisms.**
- `PlaceTree.SlicePositions`, `PlaceRenderer.SliceLength`'s twin: the slice's positions at execution (a specified length through `CobolNum.Position32`, an omitted
  one to the end of identifier-1 floored at zero, §2023:8.4.3.3.4 GR5c). `ReceivingStore.SliceStorageArea(EmitBuilder, …)` decodes a national or usage-bit slice
  from the group's bytes fitted to the bytes those positions occupy (§2023:14.9.25.4 GR4, §2023:8.4.3.3.4 GR6). `Math.Max` joins the tree's base-library list.
- `ReceivingStore.DynamicContent`/`DynamicCharacters` (§2023:8.5.1.10.4's whole new content, `CobolDynString.Store` at the maximum) and `AnyLengthStorageArea`/
  `AnyLengthWidth` (§2023:13.18.2.4 GR1b's carrier length) are `EmitGroupToElementaryMove`'s two arms as nodes; `AlphanumericMove.TryBuildRunTimeWidth` is
  `ConvertSource`'s two arms for an alphanumeric or national item or literal (a figurative constant filling an ANY LENGTH item).
- `PlaceTree` reads a group's image or bit or national positions through its group channel (`SendingGroupImage`, `SendingGroupValue`, §2023:8.4.3.3.3 SR1) and
  stores a non-occurs-depending one back through `WriteGroupImage` or `FromBits`/`FromNat`.

**Proof.** `compare_oracle.py --conversion` over fifteen families, base 6a105bdb6c: `117 of 24753 cases moved their tree and/or C# text and nothing else: the
Roslyn IL and the diagnostics are identical`. `GroupMoveTests.TheRunTimeWidthReceivers_AreMoveStatementNodes` holds thirteen statement shapes; a run of national
slices of a dynamic-length and an ANY LENGTH item printed `PAB†` and `WXCD`, GR4's unconverted bytes.

**Self-review.** The text forms of the slice length were mirrored arm for arm, so the IL could not move (`(long)` of an `Occurrence` is its implicit operator in
both); the slice length is built once per use, as the text evaluates it; the stale "not numeric, PB6894" remark on `ReceivingStore.IsCharacterArea` went with the
change. What stays text is named in each note's landing addendum: a slice over a numeric item's image, an occurs-depending group's current-extent store, an
`ALL literal` into a run-time-width receiver, a figurative constant into a dynamic-length one, the READ of a dynamic-length record.

**Targeted tests.** `dotnet test --filter` over the group MOVE, PlaceTree, ReceivingStore, AlphanumericMove, RecordAreaStore, RuntimeRefs, converted-family and
emit-tree classes: `Passed! - Failed: 0, Passed: 199`.

