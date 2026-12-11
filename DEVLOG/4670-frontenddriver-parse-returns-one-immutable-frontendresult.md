## Entry 4670 — 2026-12-11 05:38 PST — FrontendDriver.Parse returns one immutable FrontendResult; DebuggingLineRewriter is the one decider of WITH DEBUGGING MODE (PB6244 step 1, PB6242)

**PB6244, step 1 (status half).** `FrontendDriver` kept the result of a parse in eleven mutable last-parsed-source properties
(`LineMap`, `Directives`, `Areas`, `CopyNames`, `ListingTrace`, `ReferenceFormats`, `UnitFacts`, `ResultantText`, `TextClasses`), which `Parse` set unevenly:
the failure arm set the line map, the listed pass and the directives and left `Areas` and `CopyNames` at their earlier values, the success arm set all,
and a source whose text was never read set none. `Parse` now returns `FrontendResult` (`Tree` or null, `LineMap`, `Directives`, `Areas`, `CopyNames`,
`ListedPass`), built once per pass (`passResult`) and returned from every exit; the speculative `firstFailure` keeps that pass's whole result, so the failing
pass reports its own `Areas` and `CopyNames`. The properties and the private `ListedPass` struct and `Listed(...)` setter are deleted. A pass's working line map
is `FixedFormAreas.LineMap` (new accessor), which the lex and parse stages and the debugging-line reporters read in place of the driver property. Every caller moved
in the same change: `CompilerDriver.CompileCore`, `ListingFacts.DepositFrontend(FrontendResult)`, `ParseNodeReader.Read` and 66 test files (`.Tree` where only the tree is asked,
`parsed.<fact>` where a fact is). DESIGN-architecture-review §8.3 has the `Frontend.Pipeline.FrontendDriver` row; the four extractions and the options record of the
2026-12-10 decision stay the note's (addendum `kb/Work/PB6244/2026-12-11-step1-landed.md`).

**PB6242 (status landed).** The mode of a source unit was decided twice, and a third time in the version pass's parse arm: `DebuggingLineRewriter.DeclaresMode` with
`UnitFrame` inheritance on the tokens; `DataBinder.BindDeclarations` OR-ing `debuggingModeClause` into the slice with `ConfigurationStep.Inherit` copying it down; and
`VersionConformancePass.ParseArm._debuggingModeDeclared`, set when the clause was visited. The rewriter is now the one decider: `DebuggingLineReading.DebuggingModeUnits`
(`Parsing/DebuggingModeUnits.cs`, the header offsets of the units in the mode) is stored on the tree beside `TokenRetypes`. `BindSession.DebuggingMode` seeds each unit's slice
in `ConfigurationStep.Produce(source, unit, debuggingMode)` (programs in `BinderDriver`; interface, class and both class halves in `OoDriver`); `ProcedureTableBuilder.DeclCollectSection`
reads the slice unchanged; the parse arm reads the fact on entering each unit (program, contained program, class, interface, method) and restores the container's on leaving it. Deleted: the clause
OR, the `Inherit` copy, the arm's clause-visit assignment. `Rewrite` also stops returning early on a source with a DEBUGGING word and no debugging line below COBOL-2002, so the fact is
complete at every edition. Known edge: a class or interface EXPANDED from a parameterized skeleton is parsed from substituted tokens (`FragmentParse`), whose header offsets need not be in
the written text's set (not probed), so such a unit may read "no mode" where it once read its own clause; the construct needs a generic class whose method holds USE FOR DEBUGGING.
§1985:XV.2.1.3 GR2 did not move: the PB1088 witness (`pb1088_dbg_contained`) prints OUTER / N=MAIN / N=P-IN / INNER as before. `DebuggingModeUnitsTests` (3 tests) pins the fact for a
container and its contained program (on), a separate sibling (off), a program with no clause, a function and a class (on) and an interface (off).

Proof of neutrality: see the report's oracle line (`compare_oracle.py --base 52fe76447d`).

