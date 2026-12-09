**2026-11-28, lead filed by the enqueue clerk.** Source: `E:/COBOL-coord/scratch/reports/w20262194g-PB6280-report.md`, New defects 1. It is the same mechanism as this note (the level-number re-read from token text at every consumer), so it is filed beside it and takes no new id.

Two additions to this note's site list, verified at origin/main a7267137a7:

- **CA1806 (the analyzer rule PB6280 fixes elsewhere):** six sites call `int.TryParse(<entry>.levelNumber().GetText(), out int lvl);` and discard the bool, so a level spelling the parse refuses silently becomes 0 with no test of the result: `DataBinder.cs:738`, `ReportSectionBinder.cs:782, 1615, 2002, 2169, 2386`. Each is a fifth, sixth, ... answer to "what does a refused spelling mean" (this note's Scenario names four). The wave that makes one reader removes all six; no per-site `_ =` or `if (!...)` patch may be added, because that would write the disagreement in a new place.
- **The same parse written as an expression** (the report-group and conformance copies this note's Target already names as riding the reader): `DataBinder.EntryOrder.cs:101, 323` (-1 on failure), `ReportModel.cs:233` (0), `ReportSectionBinder.cs:3001` (and the neighbouring `:745, 903, 1459, 3003, 3010, 3013`), `VersionConformancePass.cs:1880` (`NumberStyles.None`), `SymbolTableFinish.cs:326` (0).

The drift test this note's Target asks for (no `levelNumber().GetText()` parsed outside the reader) covers every line above. PB6280's CA1806 fix does not touch these sites; its root cause is separate.
