## kb/Work PB6367: no C# file imports its own or an enclosing namespace

The PB2245 rename of `WiseOwl.Cobol.Frontend.Generated` to `WiseOwl.Cobol.Frontend.Parsing` rewrote every import
textually, so the 34 files of `src/WiseOwl.Cobol.Frontend/Parsing/` that already declared the new namespace kept a
`using WiseOwl.Cobol.Frontend.Parsing;` line importing themselves; `LiteralScreen.cs` carried a comment on it that still
described the old `Generated` import.

**Re-probe.** At 4c9dbe7e4b, `git grep -l "using WiseOwl.Cobol.Frontend.Parsing;" -- src/WiseOwl.Cobol.Frontend/Parsing`
listed 34 files, every one declaring `namespace WiseOwl.Cobol.Frontend.Parsing`.

**Sweep.** A scan of every tracked `.cs` file for a using of the file's own namespace OR an enclosing one found 38
lines: the 34, three files of `WiseOwl.Cobol.Compiler.Binding.Model` importing their parent `WiseOwl.Cobol.Compiler.Binding`,
and one false positive (`EditionCiteAnalyzerTests.cs`, whose namespaces sit inside planted source strings). The 37 real
lines are deleted; after the change the scan finds only the false positive.

**Witness.** The build does not enforce IDE0005, so "0 warnings" could not see the line. The new RepoDrift test
`SelfNamespaceImportDriftTests` sweeps the tracked `src/` and `tests/` C# tree (directives and declarations at column 0,
so an indented planted namespace is not a declaration) and fires on a planted source holding the PB6367 shape and a
parent import, while passing a sibling, a child, a `using static` and a namespace inside a string.

**Tests.** `dotnet build WiseOwl.Cobol.sln -c Debug`: 0 Warning(s), 0 Error(s). RepoDrift filter
(SelfNamespaceImport, TrackedTreeScope, NulByte): Passed 15, Failed 0. Unit filter (LiteralScreen,
DebuggingLineRewriterTests, UnterminatedLiteralTokenTests): Passed 71, Failed 0. Semgrep verify PASS. No inventory row:
`closes_rows: []` with its reason.
