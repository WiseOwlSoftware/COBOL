## 2026-12-03 - the cross-references of the conformance reasons cite their edition (wave 20262297 group D)

**Re-probe on main e25341c8bc.** The first landing holds: `oo-interface-arg-mismatch` at `--std 2002` prints COBOL0828 with
`(ISO §2002:14.7.1.2.1 rule 2)`. The same compile's COBOL0826 (`INVOKE "New" RETURNING 'C'`, the standard class BASE's
lane in `OoBinder`) still printed `(ISO §2023:14.8.3.3 rule 1)`, and the reasons' cross-references to other chapters
still printed 2023 numbers below 2023, as the first landing's "Not done here" paragraph said.

**Fix.** `ConformanceClauses` now carries every designator a conformance reason cites, so no reason writes one of its own:
the chapter's parameters, argument-count, returning and returning-general clauses, and the rules of other chapters a
reason cross-references: type equivalence (§2002:8.5.3, §2014:8.5.3, §2023:8.5.3.1), variable-length groups (§2014:8.5.1.9 and
§2014:8.5.1.9.2 at 2002 and 2014, because COBOL-2002 has none; §2023:8.5.1.12, .1 and .3), NULL (§2002:8.4.2.10.2,
§2014:8.4.2.10.2, §2023:8.4.3.10.3), the group move (§2002:14.8.24.3 GR2, §2014:14.9.24.3 GR4, §2023:14.9.25.4 GR4), the SET
rules (`ObjectReferenceSet.Rules2002/2014/2023`, which `OoConformance.SetRules` reads too), arithmetic expressions
(§2002:8.8.1, §2014:8.8.1, §2023:8.8.1.1) and the universal INVOKE's ANY LENGTH ban (§2002:14.8.22.3 GR7c,
§2014:14.9.22.3 GR7c, §2023:14.9.23.4 GR7c). The compile-time wrappers (`OoBinder`'s BASE-method RETURNING, argument-count,
missing-RETURNING and returning-conformance messages; `ParameterConformance`'s SET-rule returning reason and carrier
residue) cite their edition, and `CallBinder`'s and `CallSyntaxRules`' hand-written chapter designators now read the table.
`ActivationClauses.ClauseDifference`'s restricted-pointer text cited "§2023:14.8.2.3.2 rule 4" (rule 4 is the ACTIVE-CLASS
rule); it now cites the class-pointer paragraph's clause and the type equivalence.

**Goldens.** `pb6717-invoke-returning-cites-2002` (refused at 2002, `(ISO §2002:14.7.2.2 rule 1)`) and
`pb6717-invoke-returning-cites-2014` (refused at 2014, `(ISO §2014:14.8.2.2 rule 1)`); `pb1164`'s expectation names the rule's
text, which every edition prints, in place of the 2023 number. `ConformanceClausesEditionTests.EveryCrossReference_CitesItsEditionsRule`
requires that no reason below 2023 print a §2023 number, and that no reason at 2023 print an older edition's number.

**Left, by decision of scope (leads in the wave report):** `ActivationClauses.MoveViolation` (its SR1, SR2 and SR9 texts and the
`MoveCitations.Iso2023` it passes) keeps the 2023 MOVE numbers that kb/Work PB4950's `MoveCitations` doctrine gives every edition
from 2002 on, and a MOVE citation table per edition is its own change; the run-time-only reasons (`ActiveClassReturningViolation`,
`ActivationConformance`, `CobolObject`) have no edition and cite 2023; the MATCH and signature texts (`ActivationMatch`,
`ActivationSignature`, §2023:9.3.6 / §2023:9.3.8.2.3) and the rest of `OoBinder`'s INVOKE messages are other mechanisms.

No inventory row closes: the change is diagnostic text only, and no row names the wording.
