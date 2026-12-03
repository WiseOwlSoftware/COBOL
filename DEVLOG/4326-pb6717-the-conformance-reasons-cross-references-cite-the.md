## Entry 4326 — 2026-12-03 09:45 PST — PB6717: the conformance reasons' cross-references cite the edition in force

**Re-probe.** At `--std 2002` the INVOKE conformance case `oo-interface-arg-mismatch` printed COBOL0828 with
`(ISO §2002:14.7.1.2.1 rule 2)`, so the first PB6717 landing held. The same compile's COBOL0826 for `INVOKE ... "New"
RETURNING`, from the BASE-method lane in `OoBinder`, still printed `(ISO §2023:14.8.3.3 rule 1)`. The relation's
cross-references to other chapters (type equivalence, variable-length groups, NULL, the group move, the SET rules,
arithmetic expressions, the universal INVOKE's ANY LENGTH ban) also still printed 2023 numbers at 2002 and 2014.

**Mechanism.** `ConformanceClauses` held only the chapter's own clauses, so each reason wrote its cross-references as
2023 literals. The table now carries every designator a conformance reason cites, one instance per edition. Each
designator was checked with `cite.py --check`. A rule COBOL-2002 lacks, the variable-length group, is cited at
COBOL-2014, the edition that introduced it. The SET designators now live once, in `ObjectReferenceSet.Rules2002/2014/2023`,
and both the table and `OoConformance.SetRules` read them. `CallBinder` and `CallSyntaxRules` used to hand-write the
chapter designators; they now read the table. `ActivationClauses.ClauseDifference` cited "§2023:14.8.2.3.2 rule 4" for
two restricted pointers, but rule 4 is the ACTIVE-CLASS rule. It now cites the class-pointer paragraph's clause and the
type equivalence.

**Goldens.** `pb6717-invoke-returning-cites-2002` is refused at 2002 with `(ISO §2002:14.7.2.2 rule 1)`, and
`pb6717-invoke-returning-cites-2014` is refused at 2014 with `(ISO §2014:14.8.2.2 rule 1)`. Both expectations were derived
from §2002:14.7.2.2 / §2014:14.8.2.2 item 1 and SET SR12 a). `pb1164`'s expectation now names the rule's text, which every
edition prints, instead of the 2023 number. `ConformanceClausesEditionTests` pins each cross-reference per edition and
requires that no reason print another edition's number.

**Rows.** None: the change is diagnostic text only.

**Self-review.** The drift test `NoOtherVerbBinder_ComparesAReturningItemItself` failed on the first draft. It showed
that the BASE-method RETURNING lane in `OoBinder` asks `ObjectRefAssignmentMismatch` itself; the regex had never
matched it. The edit names the clause in a local; the lane itself is filed as a lead. Left as leads: the MOVE citations
(kb/Work PB4950's `MoveCitations.Iso2023` from 2002 on), the MATCH and signature texts, and the rest of OoBinder's
INVOKE messages.

**Tests.** Unit (filtered): `Passed! - Failed: 0, Passed: 3810`. Conformance (filtered): `Passed! - Failed: 0, Passed: 278`
and `Passed! - Failed: 0, Passed: 1736`.

**Replay after a train red.** Train 20261203T132638Z went RED on one case only,
`AnalyzerBuildsOnceDriftTests.OneReleaseBuild_BuildsTheAnalyzerOnce_AndASecondNotAtAll`. Both of its Release builds were
killed at 360 s after about 10 s of processor time on a host that was 100 % busy: a harness non-observation (kb/Work
PB6641; the addendum records this train). The three commits were cherry-picked onto main 33175b640a. The one conflict was
`scripts/spec/data/cite-resolve-baseline.json`, which was regenerated from main's copy with `--write-baseline` (1814 to
1811). The COBOL0826/COBOL0828 re-probe at 2002 still prints `(ISO §2002:14.7.2.2 rule 1)`. On the replayed tree:
Unit (filtered) `Passed! - Failed: 0, Passed: 4112`; Conformance refusals `Passed! - Failed: 0, Passed: 12740`.

