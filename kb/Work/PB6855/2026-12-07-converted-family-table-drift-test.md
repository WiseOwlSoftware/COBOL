## 2026-12-07 - W1-3 owes the drift test that holds ConvertedFamilySources.txt equal to EmitFamilies.Sources

PB6857 (W1-11, branch `pb6857-fix-lane-idiom`) made analyzer WOCA0006 (`ConvertedFamilyRawTextAnalyzer`) refuse a `CodeWriter` or
`CSharpRecorder` call, or a method group of one, in each file that `src/WiseOwl.Cobol.Lowering/Tree/ConvertedFamilySources.txt`
lists. The analyzer cannot reference the product it judges, so that table is a committed copy of the sources of every Converted or
Lowered row of `EmitFamilies.Sources`, the table this note (W1-3) introduces. The round-1 review of PB6857 (finding R1-1,
`E:\COBOL-coord\scratch\reports\w20262358c-PB6857-review-r1.md`) found that only PB6857 recorded this bridge; neither W1-3's spec
nor its branch named it.

**W1-3's deliverable:** a drift test in `tests/WiseOwl.Cobol.Tests.RepoDrift` that holds `ConvertedFamilySources.txt` equal to the
sources of every Converted or Lowered family in `EmitFamilies.Sources` (one repository-relative path per line, forward slashes),
with the `WISEOWL_WRITE_...` regenerate idiom of the sites file. Without it, a family that converts and is not added to the table
goes unchecked by WOCA0006.

What the analyzer already covers by itself since the R1-1 fix: an entry that names no source file of the lowering compilation (a
file renamed or moved, a letter-case difference) is build error WOCA0008, and the lowering compilation without the table is
WOCA0007. A missing entry is the one case only the drift test can catch.
