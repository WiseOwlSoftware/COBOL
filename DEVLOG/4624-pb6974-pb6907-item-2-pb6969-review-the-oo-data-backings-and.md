## Entry 4624 — 2026-12-10 07:36 PST — PB6974, PB6907 item 2, PB6969 review: the OO data backings and the segment table's reads become emit-tree nodes

Wave 20262435, fix-lane group D (account 2 operator), base 56d9d5af4b.

**PB6974 (landed).** Re-probe: the hatch ratchet held `OoEmitter.EmitExternalBackings`, `EmitPointerBackings` and `EmitExternalDescribes`, each writing raw
text into the program class or an OO class half. They are now `ExternalBackings`, `PointerBackings` (each an `ImmutableArray<EmitMember>`: the EXTERNAL
cell property `ExternalStore.Cell(name, seed)`, the BASED cell field or `CobolPtr.Deref` property, and their by-reference record backings) and
`ExternalDescribes` (a `MethodDecl`: the program's `DescribeExternals()` or the class half's static `__DescribeExternals(int)`), written through
`CodeWriter.Member`. Two checker findings shaped it: a multi-line property carries own-line comments only, and the descriptor argument's conversion is
explicit (B2). The three ratchet entries left `UnconvertedCSharpSites.json`. `char_call.85.g.cs.txt` was re-recorded: the change intends a C# text
change only (`_redef_WS_ARG` prints as a block-bodied getter), and the oracle proved the IL identical. Nine inventory rows that cited the old method
names were re-sited by `record_verdicts` batches (1985, 2002, 2023); GAP unchanged (1985 0, 2002 2558, 2023 0).

**PB6907 item 2.** The tree gains `ValuePlace` (the temporary that holds a value, `EmitBuilder.ValueAt`): the C# printer prints the value, the IL
printer spills it to a local of its own and takes that local's address. Rule B14 restricts it to a read-only address (planted defects B14, B14b
CS1510, B14c CS0131). `DispatchEmitter.SegmentOf` reads `__SegOf[pc]` through `ReadOnlySpan<byte>.get_Item` (a new base-library member, `ref
readonly`), so an independent segment's two dispatch statements are nodes and the `SegmentEnter`/`SegmentLastUsed` text doors are gone.
`RuntimeRefsDriftTests` now recognises a `ref readonly` return by its `modreq(InAttribute)`, which reflection does not report as `IsIn`. Item 1 (an
OO method's local-function dispatcher) remains open.

**PB6969.** Adversarial review of the drafted copy-of-an-imported-class design: accepted with amendments R1 to R4 (addendum beside the note,
`docs/OO_DESIGN.md` heading and amendments paragraph).

**Not done, with reasons in the report:** PB6975, PB6977, PB6978, PB6979 (blocked on the text-only I/O store primitives), PB6980 (needs a redesign of
the unit mechanism under the ratchet key), PB6907 item 1.

**Verdicts.** Oracle (`compare_oracle.py --conversion`): PB6974 772 of 24471 cases moved tree/C# text only, IL and diagnostics identical; PB6907
`--families ProgramShell` 791 of 24471, identical. Unit (Lowering, EmitTree, Cil, Dispatch, Segment, Alter, Oo, External, Pointer): Passed 5173/5173.
Characterization 39/39. Solution build 0 warnings 0 errors.

**Finisher (the CODE READ LANDING stop).** The reshape changed the text of the member three stored 1985 code reads named (`OoEmitter.EmitExternalBackings`), so `code_read_landing` owed a re-read, not a re-site. An independent reader and refuter re-read 1985-GR-X.1.3.6-1, 1985-GR-X.4.5.4-1 and 1985-GR-X.5.3.4-9 at the merged head (3 CONFORMS, 3 UPHELD; `code_reads.py import --replace`). The gate that followed was RED on NIST SQ214A, the PB6964 hang, and it took the first stacks of that hang: both land in the kept entry mutex's per-record lock-file rename (`kb/Work/PB6964/2026-12-10-...`). It was also RED on `HungChildStacksTests`, which held a stack read to the observer's 20 s capture budget. `HungChildStacks.Capture` now takes the budget as a parameter, and the test passes `Timeout.Infinite`.

