## Entry 4352 — 2026-12-03 23:11 PST — File PB6751: LINAGE-COUNTER OF a report-name is explained as a GLOBAL file-scope fault

Filed kb/Work/PB6751 (defect, LOW, misleads_diagnosis) from the branch review of train-20261203T233643Z-b3, finding R1-1:
`CounterResolver.LinageFileOf` explains `LINAGE-COUNTER OF <report-name>` with the "names no file this program can reference
... GLOBAL clause" message, the same wrong-cause wording PB6713 fixed for LINE-COUNTER and PAGE-COUNTER qualified by a
file-name. No code changed; the note carries the mechanism and the sites. A grep of kb/Work for LinageFileOf and
LINAGE-COUNTER qualified by a report-name found no earlier note.

