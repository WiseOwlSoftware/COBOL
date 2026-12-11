# PB6488: the ratchet counts EditionInfo's calls only, and the sweep is cut into counted slices (2026-12-10, account 1)

This file stands beside the note (CLAUDE.md rule 8). Kind: decision. The note stays open: the sweep has not started.

**The ratchet was not exact.** `TwoArmCiteRatchetDriftTests` names a call by its method name, `.Cite(`, `.CiteRule(` and the chain forms.
Three other types declared a method of that name taking an edition and one rule: `EcRaiseSite.Cite(edition, rule, sub)`,
`SpecialNamesBinder`'s `LiteralPhraseRules.Cite`/`CiteRule(edition, item)` and `CommunicationBinder`'s private `Cite(rule)`. Their
two-argument calls counted as two-arm calls they are not (the 2026-12-09 examination's cause). Renamed to `Citation` and
`DesignatedCitation`, every caller moved; the baseline falls from 679 to 663 with no citation changed, and to 662 once `IndexNameRule.AdmitsIndexNameOnly` passes its per-edition text as its 2002 and 2014 arms (kb/Work PB6504, landed here). A new fact,
`OnlyEditionInfo_DeclaresACiteMethod`, refuses any other declaration of those names, so the scan stays exact.

**The sweep, in counted slices.** Each slice is one landing: it fills every two-arm call of its files with the 2002 and 2014
clauses (`y2002:`, `y2014:`, each checked with `scripts/spec/cite.py --check`, or `CiteByChain` once the lineage links those
editions), lowers `Baseline` by exactly its count, and leaves no two-arm call in its files. Counts at this branch (662 in all):
- **S1, report writer:** `Binding/ReportSectionBinder.cs` (78), `Procedure/Verbs/ReportWriterBinder.cs` (8): 86.
- **S2, statement validation:** `Binding/Validation/*` (62; `StatementValidation.cs` 52).
- **S3, procedure verbs A (string, inspect, sort, merge):** `StringUnstringBinder.cs` (33), `SortMergePhraseBinder.cs` (19),
  `SortBinder.cs` (10), `InspectBinder.cs` (9), `SortKeyAdmission.cs` (7), `WhenPhraseBinder.cs` (8): 86.
- **S4, procedure verbs B:** the rest of `Binding/Procedure` (about 120: arithmetic, expressions, I/O, CALL, ACCEPT/DISPLAY, conditions).
- **S5, data division:** the `Binding/*.cs` files outside `Procedure`, `Validation` and `Passes` (about 270; `DataBinder*` 27,
  `FileControlBinder*` 17), cut again at dispatch so no group exceeds about 90 sites.
- **S6, passes and validation:** `Binding/Passes` (36), `Compiler/Validation` (21).
- **S7, front end and editions:** `Frontend/*` (56), `Editions/*` (4), the analyzer (1).
A slice's report states its count before and after; a slice that cannot fill a site (no 2002 or 2014 counterpart) cites that
edition's own rule of the same effect or records why it has none, never the 2023 clause.
