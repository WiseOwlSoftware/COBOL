## Entry 4395 — 2026-12-05 01:11 PST — A paragraph-name or section-name qualifying LINE-COUNTER in a report clause is explained as a procedure-name

PB6772. Re-probe on this tree: `SOURCE LINE-COUNTER OF MAIN-PARA` in a report group still drew the GLOBAL report-scope wording
of COBOL2729, because `StatementBinder.Bind` bound the report-section clause expressions before `CollectParagraphs` declared the
procedure-names, so `CounterResolver.DeclaredAsOtherThan` found no procedure-name. Fix: collect the procedure-names first, then bind
the report clauses (still before any statement); the probe is unchanged. After the fix the message says MAIN-PARA is declared as a
procedure-name and only a report-name can qualify LINE-COUNTER. `DeclaresProcedureName` has one caller, so no sibling arm exists;
class method rosters are untouched (method-local names, §2023:8.4.6.1). Golden `pb6772-counter-qualified-by-paragraph-name-in-report-clause`
plus a four-row unit theory (both counters, paragraph and section, 85 and 2023). Targeted runs: EditionCitationTests, ReferenceIdentificationDriftTests
and ResolutionModeDriftTests 63 passed; Report/Counter/Diagnostic filter 13382 passed, 0 failed.

