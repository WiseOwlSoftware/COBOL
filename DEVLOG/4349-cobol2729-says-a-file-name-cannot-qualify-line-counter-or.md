## Entry 4349 — 2026-12-03 21:03 PST — COBOL2729 says a file-name cannot qualify LINE-COUNTER or PAGE-COUNTER

PB6713. The re-probe on this build showed `LINE-COUNTER OF <file-name>` drawing COBOL2729 with the GLOBAL report-scope explanation ("names no report this program can reference ... GLOBAL clause"), though the file is visible and the fault is the kind of name (§1985:XIII.3.5.3 SR3, checked with cite.py).

Fix in `CounterResolver.ReportOf`: after the report lookup fails, `IdentifyFile(q, report: false, NameReach.Qualifier)` (no listing occurrence recorded) separates the file-name case, which now says a file-name cannot qualify the counter and only a report-name can, citing the edition's counter rule (SRL2.9/SRL2.10, SR9/SR10) plus §1985:XIII.3.5.3 SR3 at 85. LINE-COUNTER and PAGE-COUNTER share the one code path, so both are fixed. Other unresolved qualifiers keep the scope message.

Goldens: `pb6713-counter-qualified-by-file-name`, `pb6713-page-counter-qualified-by-file-name` (refused at every edition, COBOL2729); `EditionCitationTests.CounterOfAFileName_SaysOnlyAReportNameQualifies` asserts the wording at 85 and 2023. Verdicts: EditionCitationTests 26 passed; conformance filter pb6713 8 passed; generate.py --check GREEN.

The first train gate went RED on the two-arm Cite ratchet (690 calls against 689): the new citation was a two-arm `Cite(a, "")`. It now names its 2002 and 2014 arms (`y2002: "", y2014: ""`), the rule of those editions being cited by `CounterQualificationRule` already, so the ratchet stays at 689.

