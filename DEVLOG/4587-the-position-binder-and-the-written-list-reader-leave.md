## Entry 4587 — 2026-12-09 13:15 PST — The position binder and the written-list reader leave SubscriptBinder; one failure payload for every bound error node; one image edit for the string carrier

Wave 20262184 group F, six of the eleven notes of the PB1754 review cluster it was handed, each a behavior-neutral
restructuring (or, for PB6251, an allocation change with the same characters in the same positions).

**PB6290, PB6301 (SubscriptBinder).** About 600 of SubscriptBinder's 1290 lines were not subscripts. The ordinal-position
binder that reference modification shared (`BindPosition`, the direct walk, `MaterializePosition`, `ResolveSubscriptName`, the
§2023:8.8.1.1 operand screens, `PositionRead`, `SegmentPosition`, `PositionSegment`) is now `PositionBinder`, composed by the
funnel as `ReferenceResolver.Positions` and called directly by `SubscriptBinder` and `RefModBinder`. The static reader of a
written list (`LeafTokens`, `IsNameToken`, `SegmentsOf`, `GiveAwayClosingList`, `GivenAwayOperand`, `CollectCuts`) is now
`WrittenListReader`, which the intrinsic argument lists, CONSTANT entries, the report writer and the SEARCH ALL rules call by
that name. The PB6292 subscript-shape screen stays a subscript rule: `SubscriptBinder.BindSubscript` asks it before the
position binder, in the order `BindPosition` asked it. The direct-read admission (`HasDirectRead`, was `HasPositionOverload`)
is decided from the item's description (a Tier-B class member, a group, a promoted image, a non-float numeric item, a
character category), never from `DataItem.ElementType` against the Roslyn runtime's overload list; the carrier lists moved to
`RuntimeApi.PositionReadCarriers` / `PositionDigitsCarriers`, `PositionRenderer` checks an item read's carrier against them
and fails loud, and `PositionCarrierOverloadDriftTests` holds the description test to the lists over every category, usage,
width and sign. 29 inventory code-location witnesses were re-sited by `record_verdicts` batches (2023 17, 1985 6, 2002 6),
each old reference retired by name, GAP unchanged.

**PB6243.** `DebuggingLineRewriter.Rewrite` returns one immutable `DebuggingLineReading` per call instead of appending into
five optional caller-owned collectors, so `FrontendDriver.LexAndParseOnce` keeps the last lex attempt's reading and clears nothing
by hand. `MarginRCutScreen.Warnings` returns `IReadOnlyList<Diagnostic>`.

**PB6315.** `ProcedureTableBuilder.OpenSection` and `CollectSectionBody` are the one section collection both the
nondeclarative and the declarative arm call; `CollectDeclaratives` is the one declaratives walk of a program and a method.

**PB6251.** `ImageEdit` is the one copy-on-write edit of a character image (a pooled working copy, one n-character
result); the seven splice kernels edit through it, so each call allocates n characters, not 2n. STRING writes one `char[]`
working image per statement (`StringTransfer` is now `void` over that buffer), so k sending operands into an n-character
receiver cost O(n), not O(k·n). The changed public signature bumped the runtime major (`abi_pin.py bump --runtime-major`).

**PB6310.** `BoundFailure` is the one failure payload, with the four generic factories `Refused<T>` / `Report<T>` /
`Unbuilt<T>` / `Carry<T>` over `IBoundErrorNode<T>`; the four channel error nodes wrap it behind private constructors, so
the boolean channel gained Report and Unbuilt and the condition node its unbuilt mark, while the condition channel keeps its
COBOL2319 ledger descriptor. `ConditionBinder.Refused` is gone; 186 call sites name the factory. The architecture edge
`Bound -> Binding` fell by two measured pairs (41 to 39 on the merged tree).

**The oracle.** `compare_oracle.py --base ee7b1070c3` on the first two notes: `=== ARCH-ORACLE: IDENTICAL — 23763 cases`.
On the head with PB6251: 9191 cases differ, every one by the runtime version stamp the ABI bump moves (35.0.0.0 -> 36.0.0.0);
with the stamp normalized 167 cases differ, every one a STRING statement whose working image is now a `char[]`.

**Left for successors:** PB6289 (the report site and the per-resolution deferral and capture as construction arguments and
returned values), PB6242 (debugging mode decided once), PB6244 (Frontend decomposition), PB6245 and PB6246 (the runtime
value library's upward edges to Intrinsics and Control).

**Brought up to main (finisher, 3602 commits).** Main had meanwhile typed the carrier (kb/Work PB6849: `DataItem.Carrier`,
`CarrierKind`, the binder's two carrier sets as `FrozenSet<CarrierKind>`). The binder still admits a direct read from the
description alone, and the two sets now live in the backend as carrier kinds (`RuntimeApi.PositionReadCarriers`,
`PositionDigitsCarriers`), printed by `CSharpTypes.EmitType` for the reflection comparison; `PositionRenderer` checks
`Carrier.Kind`. Main's edits to the moved members (PB6388's recording of a subscript's constant or item, the edition-chain
citations, the name tables' `NameClasses`, `UserWordDeclarations`, `Prototypes`, `Procedures`) were carried into
`PositionBinder`, `WrittenListReader` and the section helpers; main's new callers of the moved members and of the old error
node factories were renamed in the same sweep; `StringTransfer` keeps main's `[GeneratedCodeCallable]` with the `void`
signature, and the runtime major was re-bumped over main's (43 to 44).

