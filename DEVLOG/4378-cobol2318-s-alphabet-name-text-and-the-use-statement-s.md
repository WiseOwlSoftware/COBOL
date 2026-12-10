## Entry 4378 — 2026-12-04 18:43 PST — COBOL2318's alphabet-name text and the USE statement's citations take the edition in force; PB6722 re-verdicted

Wave 20262321 group C (kb/Work PB6761, PB6746, PB6722).

**PB6761.** `ConditionBinder.RefuseNonCondition` built COBOL2318's alphabet-name message from a fixed prefix ("which forms a class condition only after the
identifier it tests") and an edition-chosen suffix. At `--std 85` the suffix said an alphabet-name is no class-name, so the message asserted and denied the
same thing. The prefix is now chosen by `EditionInfo.Cite` with the suffix: the 85 text reads "alphabet-name 'AL1', which is no class-name, and the class
condition is written identifier IS [NOT] class-name (§1985:VI.6.3.1.2)", and 2002, 2014 and 2023 keep their text. Golden
`pb6761-alphabet-name-as-condition` (refused at every edition), pinned by `AnAlphabetNameAsACondition_ClaimsAClassConditionOnlyWhereTheEditionHasOne`.

**PB6746.** Re-probe at `--std 85`: USE BEFORE REPORTING naming no report group printed `(ISO §2023:14.9.49.3 SR9)`. The five `UseStatementBinder` messages that
typed an ISO 2023 clause now route through `EditionInfo.Designated(Edition.Cite(...))`: Format 2's SR9 (`§1985:XIII.4.9.3 SR2`, `§2002:14.8.45.2 SR9`,
`§2014:14.9.45.2 SR9`; both messages, one `UseReportingRule`), Format 3's SR13 and SR14 (`UseExceptionNameRule`; 2002 and later share one number at each
edition) and the unknown-file refusal's clause. `DiagnosticCatalog.DeclarativeUseRule` records `§1985:XIII.4.9.3 SR2` as a 1985 rule, which the suite's
edition-citation audit asks. Golden `pb6746-use-before-reporting-not-a-report-group`, pinned per edition by
`AUseBeforeReportingNamingNoReportGroup_CitesTheRuleOfTheEdition`.

**PB6722 re-verdicted, retired.** The StrongType and ConstantRecord agreement is stated only by §2023:14.8.4.3. The 2002 and 2014 rules name VALUE and size, so a
bind-time refusal there would refuse source those editions accept, and at 2023 the rule is the run time's by design (the outcome is specified). No code change.

Targeted tests: EditionCitationNetDriftTests 17 passed; the two new refusals 8 passed (WiseOwlRefusal_RefusesTheSourceWithItsDiagnostic); ExceptionConditionConformanceTests
and the RepoDrift citation/designation set passed.

