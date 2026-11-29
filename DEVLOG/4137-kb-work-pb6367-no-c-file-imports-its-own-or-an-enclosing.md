## Entry 4137 — 2026-11-29 10:11 PST — kb/Work PB6367: no C# file imports its own or an enclosing namespace; PB6344: IntrinsicCatalog.Build's block comments state the live catalog, and a drift test holds them

### kb/Work PB6367: no C# file imports its own or an enclosing namespace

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

### PB6344: IntrinsicCatalog.Build's block comments state the live catalog, and a drift test holds them

**The mechanism.** `IntrinsicCatalog.Build` carried two comments that contradicted the rows beneath them (R2 finding
`data-binding-6--code--f1#2` of the PB1754 review). The COBOL-2002 block heading read "implemented where the runtime body is
trivial; Deferred otherwise", and the A.4.9 locale paragraph read "documented non-support until their increment lands".

**Re-probe at 4c9dbe7e4b.** `grep "IntrinsicBind.Deferred"` over the file finds it only in two doc comments, and no `Add` row
binds anything but `IntrinsicBind.Runtime` or `IntrinsicBind.Fold`, so both comments were stale as the note said.

**The fix.** The heading now says every 2002 row binds Runtime or Fold, and names the new `IntrinsicBindDriftTests`, which
holds every clause 15 function's row to Runtime or Fold. Before this nothing checked the claim. The test was mutation-checked:
with ABS set to Deferred it fails, reporting "ABS binds Deferred". The locale paragraph keeps only the live facts: the
positional `[locale-name-1]` (§2023:15.51.2 to 15.54.2, each cite-checked), the `l` kind (§2023:15.3 AR8) and CobolLocale.*.
The sibling sweep found the same retired history in the same file. The STANDARD-COMPARE paragraph explained its ArgKinds column
by the deleted `Unsupported` member, and a "⚙ Until PB64 T4" paragraph described the COBOL1518 route. Both now state the
current facts only, and the history stays in the DEVLOG. A repository grep for the stale phrases in `src/` found no other site.

**Neutrality.** The `src/` diff changes comment text only. The one code line it touches, the LOCALE-TIME-FROM-SECONDS row,
loses only its trailing "— LIVE (PB64 T4)".

**Goldens.** None. This is a behavior-neutral comment correction, and the note closes no inventory row (`closes_rows: []`,
with its reason).

**Targeted tests.** The unit intrinsic drift classes (IntrinsicBind, IntrinsicIntroduction, IntrinsicArgumentClass,
IntrinsicEditionClauses, Intrinsic1989Module): `Passed!  - Failed:     0, Passed:    49`.

