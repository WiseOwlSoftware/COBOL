**2026-11-30, a later finding on this note, from the PB5721 report (E:/COBOL-coord/scratch/reports/w20262141h-PB5721-report.md, New defects / leads).**

The PB5721 branch (merged as merge 34a7784787) saw `IntrinsicCitations.Clause` return the 2023 clause at `--std 2002` for a function's class message,
for example the TEST-NUMVAL-C argument-2 cross rule. At origin/main 35259e6bad `IntrinsicCitations.Clause` itself derives the edition's clause
(`edition.Cite(Clause1985, clause2023, OfEdition(.. 2002 ..), OfEdition(.. 2014 ..))`), so the residue is at call sites that do not call it:
`IntrinsicBinder.BindNumvalCFamily` builds `fmt = "§2023:15.68.2"` / `"§2023:15.94.2"` and its argument-2 messages with a literal §2023
(src/WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/IntrinsicBinder.cs, ~line 1995 on). That belongs to this note's 2002 and 2014 direction:
route those messages through `IntrinsicCitations.Clause` / `ClauseSince2002` (the argument-2 content rule is 2002-or-later, so `ClauseSince2002`),
and extend `IntrinsicEditionClausesDriftTests` to the NUMVAL-C pair. Re-grep the binder files for literal "§2023:15." citations for siblings.
