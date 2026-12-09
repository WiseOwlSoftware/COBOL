## PB6219 addendum (2026-12-04): UseStatementBinder builds two edition citations by hand

Found by account 1's review of train 20261205T001209Z (PB6761, PB6746), lead R1-1
(`E:\COBOL-coord\scratch\review-train-20261205T001209Z.jsonl`).

PB6746 added two citation helpers to `src/WiseOwl.Cobol.Compiler/Binding/Procedure/UseStatementBinder.cs` (around line
244): `UseExceptionNameRule`, which spells `§2002:14.8.45.2 <rule>`, `§2023:14.9.49.3 <rule>` and `§2014:14.9.45.2 <rule>`
through `Edition.Cite`, and the report-group rule beside it. `EditionInfo` already owns that shape: `CiteRuleFrom2002` for a
2002-and-later rule whose number is the same at every edition (SR13, SR14), and `CiteRule` for the report-group rule. The
output is the same today; the duplicate is a second place the clause numbers live (CLAUDE.md rule 4, one mechanism per job).

The fix: call the `EditionInfo` helpers and delete the two hand-built ones; the PB6746 goldens pin the output.
