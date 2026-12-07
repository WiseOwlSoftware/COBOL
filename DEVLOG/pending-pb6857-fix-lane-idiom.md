## The fix-lane idiom, enforced: analyzer WOCA0006 refuses a text-recorder call in a Converted emit family's file

PB6857, W1-11 of the PB6838 plan. `ConvertedFamilyRawTextAnalyzer` (src/WiseOwl.Cobol.Analyzers) reports WOCA0006 for a call of a
method of `CodeWriter` or `CSharpRecorder` (namespace `WiseOwl.Cobol.Lowering`) in a file named by the additional file
`src/WiseOwl.Cobol.Lowering/Tree/ConvertedFamilySources.txt`, and WOCA0007 when a compilation has no such file (a lost table must not
read as "nothing converted"). `src/Directory.Build.props` hands the table to every src project. `EmitFamilies.Sources` does not exist yet
(W1-3, PB6855), so the table is committed and empty; W1-3's one-line hookup is a drift test that writes and checks the table from
that source table. Six planted tests (`ConvertedFamilyRawTextAnalyzerTests`) cover a refusal through either recorder and a static
method, backslash paths, an unlisted file and a suffix-only name, an empty table, and a missing table.
The cobol-implementer brief, the land-a-fix skill and DESIGN-emit-tree.md section 9 state the idiom.

Ride-along fixes. (1) `IlIdioms.CallResolver` tested `modreq(InAttribute)` with Contains over the whole parameter type, so
`ref delegate*<in int, void>` read as `in`; it is StartsWith now, with a planted Cecil test that fails on the old line. (2)
`ModuleRegistrarEmitter` and `ProgramEmitter` write `ModuleNamespace.MainClass`, not the literal. (3) `CallEmitter.ValueMeta` stated its
own `NumProfile`; it now calls `PicInfo.ProfileInitializer`, and `NoEmitterWritesItsOwnNumProfileInitializer` holds the C# emitters
to that. The three `RuntimeApi.Access` constants it alone used are deleted. Re-based: no golden or snapshot (none carried the text);
the generated C# of a literal CALL argument gains `StorageLength = 0` in its profile, so the PB2116 oracle differs for programs with
one.
