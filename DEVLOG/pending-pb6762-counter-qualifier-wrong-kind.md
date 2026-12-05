## COBOL0863 and COBOL2729 say a visible name of any other kind cannot qualify the counter

PB6762: `LINAGE-COUNTER OF` a condition-name, index-name or paragraph-name drew the GLOBAL file-scope explanation. Re-probe: the
`LinageFileOf` probe enumerated report-name and data-name only. The fix is one helper, `CounterResolver.DeclaredAsOtherThan`, which asks
`Declarations.NearestDeclaration` (the name set's one ranking of every class) and then the new `ProcedureNames.Declares`; no kind is
enumerated, so a new name class is covered. The sibling arm, `ReportOf` (LINE-/PAGE-COUNTER OF), enumerated file-name only; it uses the
same helper now, so a data-name, condition-name, index-name or paragraph-name there also says only a report-name qualifies. Wording is
now "is declared as <class phrase>, and only a file-name / report-name can qualify ...", and the PB6713 and PB6751 tests follow it.
Goldens: `pb6762-linage-counter-qualified-by-paragraph-name` (COBOL0863 at every edition); theories for condition, index, paragraph and
section in both directions in EditionCitationTests. Lead: a paragraph-name qualifier inside a REPORT SECTION clause still draws the GLOBAL
wording (the procedure names are collected after the report section binds).
