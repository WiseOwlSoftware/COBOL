# PB6661, 2026-12-03: the file-key half landed, FileKeyMatching (wave 20262310 A)

**What moved.** These members left `RecordLayout.cs` for `Binding/Model/FileKeyMatching.cs` (static, in the model layer), each
with its text unchanged: `KeyWindow`, `KeyWindowOf`, `KeyWindowInFile`, `ContiguousPlaceOf`, `KeyIndexOfKeyItem`, `RootOf`,
`GenericKeyIndex`, `IsInRecordOfFile`, `KeyIndexAtOffset`, `SameClassCategoryUsage`, `CategoryOfItem` and `UsageOfItem`. The
two section comments went with them. `FileKeyMatching` imports the geometry with `using static RecordLayout`, so no moved body
changed. `RecordLayout.ExactPhysicalAdvance` went from `private` to `internal` for the moved fixed-run walk, and its text is
unchanged. The type stays in `Binding.Model` because `FileModel.CouldBeRefusedRecordKey` and `ResolveRecordFormatPass` ask
`IsInRecordOfFile` (DESIGN-architecture-review §8.1). Every caller names `FileKeyMatching`, and no forwarder is left.

**Code reads.** PB6720 re-read the key arm at pin ff0b1f8ae0, so all 13 stored 1985 reads were re-sited with
`code_reads.py resite`: 1985-GR-IX.2.5.4-4, -2.7.4-3, -4.7.4-4, -4.7.4-10, 1985-SR-IX.2.5.3-4, -2.5.3-5, -2.7.3-4, -4.5.3-2,
-4.7.3-4, 1985-SR-VIII.2.4.3-3, 1985-SR-XI.4.1.3-4, -4.1.3-10 and -4.4.3-4. The inventory rows were re-sited with
`record_verdicts`: 2023: 12, 1985: 2, 2002: 7. GAP is unchanged.

**Pinning test.** `RecordGeometryHomeDriftTests.TheFileKeyRules_AreFileKeyMatchings_AndRecordLayoutNamesNoFile` checks three
things: the key rules are declared in `FileKeyMatching.cs`, none is declared in `RecordLayout.cs`, and no code line of
`RecordLayout.cs` names `FileModel`. It went red on a planted `FileModel` in `RecordLayout.cs`.

**Sites added by this landing:** `src/WiseOwl.Cobol.Compiler/Binding/Model/FileKeyMatching.cs` (whole: new),
`src/WiseOwl.Cobol.Compiler/Binding/FileControlBinder.Resolve.cs`, `src/WiseOwl.Cobol.Compiler/Binding/Passes/ResolveRecordFormatPass.cs`,
`src/WiseOwl.Cobol.Compiler/CodeGen/Verbs/KeyedIoEmitter.cs` (callers), `docs/conformance/3/D-KWV.md`,
`tests/WiseOwl.Cobol.Tests.RepoDrift/Architecture/BackendContract.cs` (the `CategoryOfItem` string member).
