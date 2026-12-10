## Entry 4368 — 2026-12-04 14:42 PST — COBOL0863 says a report-name or data-name cannot qualify LINAGE-COUNTER

PB6751. Re-probe at --std 85 and 2023: `LINAGE-COUNTER OF R1` (a report-name) and `OF WS-X` (a data-name) drew the GLOBAL file-scope explanation ("names no file this program can reference ... GLOBAL clause"), though both names are visible and the fault is their kind. Sibling of PB6713 (the `ReportOf` arm for a file-name).

Fix in `CounterResolver.LinageFileOf`: before the scope message, `IdentifyReport` and `IdentifyDataName` (neither records an occurrence) separate the wrong-kind cases, which now say that kind of name cannot qualify LINAGE-COUNTER and only the file-name of a file with a LINAGE clause can, citing the edition LINAGE-COUNTER rule. An unseen name keeps the scope message. The 85 golden also showed COBOL0863 `Rule1985` lacked §1985:VII.3.7.4 GR9, which the existing "no LINAGE clause" arm already cited; added to the descriptor.

Golden: `pb6751-linage-counter-qualified-by-report-name` (refused at 85, 2002, 2014, 2023, COBOL0863). `EditionCitationTests.LinageCounterOfAWrongKindOfName_SaysOnlyAFileNameQualifies` covers both kinds at 85 and 2023.

