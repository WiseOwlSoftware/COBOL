## Entry 4553 — 2026-12-08 22:53 PST — PB6877: hidden sequence points are compared between the two IL writers; PB6939's wiring reported back on item 1

**PB6877 (decided and landed).** Plan r2's section 4.5 item 5 asked for equal hidden sequence points against the Roslyn image,
which cannot hold: Roslyn marks every branch target its C# lowering makes (13 in the census's three-statement program, where the
CIL lowering marked 2). A hidden point has no span, so its offset is its only datum, and that is each printer's own branch layout.
The decision: hidden points are compared between cecil and srm only, through the twin (`IlDecodedView` renders every sequence point,
a hidden one by its instruction index). The census no longer writes `d5_hidden_points`; `cil_census.py`'s `COLUMNS` drops it; the
counts stay recorded. DESIGN-emit-tree.md section 11 states the rule.

**PB6939 (not wired; report-back).** The package was to wire `CilBackend` to `IlPrinter`, promote the pilot rows and delete the
interim lowering. The re-probe found the premise false at section 4.5 item 1: ProgramShell (7 raw members), Move (9), Display (3)
and Set (15) still record raw C# text, which WOCA0006 forbids in a Converted family's files, and ProgramShell's
`DispatchEmitter.EmitDispatchMethod` is the hatch's door for every Unconverted statement family. With only the three families
that meet item 1 Converted, wiring would refuse every explicit cecil/srm compile: a sampled census (4,891 cases, cache off) has the
interim lowering writing 90 images, and 0 admitted under that table (143 if all seven pilot rows were Converted). The finding and
the four packages it needs first are `kb/Work/PB6939/2026-12-08-wiring-blocked-on-item-1.md`. The census also counts 319
nist-continuity compiles as cecil "Success" with no image and no tree, a lead in the report.

Account 1's printer-size decision is copied to `kb/Work/PB6939/2026-12-08-printer-size-decision.md`.

Tests: `CilCensusTests` 6 of 6 passed; `scripts/selftests/arch/cil_census/test_cil_census.py` GREEN.

