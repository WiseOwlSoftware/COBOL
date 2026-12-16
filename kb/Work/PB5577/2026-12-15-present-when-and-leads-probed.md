# PB5577: the two leads probed, PRESENT WHEN format 2 built (2026-12-15)

This file stands beside the note (CLAUDE.md rule 8). It answers `2026-12-15-leads-w20262488a.md` with probes and records the
PRESENT WHEN leg of S4. Each probe was compiled and run at `--std 2002` and `--std 2023` with the branch's `cobol`.

| Rule | Probe | Before (2002 = 2023) | Expected | Now |
|---|---|---|---|---|
| Lead 1: a function in a WHEN or INVALID condition with EC-VALIDATE checking off | user function TRACE6 in an 88 VALID WHEN and an INVALID WHEN, checking off | no activation | each condition evaluated, so each function activated (§2023:8.4.3.2.4 GR1: "determined when the function is referenced at runtime") | activated; fixed |
| Lead 2: INVALID condition-1 timing | an INVALID condition reading an EXTERNAL counter a function in an earlier condition increments | EC-VALIDATE-RELATION, counter 1 | the same | no defect (below) |
| PRESENT WHEN format 2 and REDEFINES selection | KIND selects BODY-1 or its REDEFINES BODY-2 | COBOL1708 | the selected view checked, the other untouched | matches; built |
| PRESENT WHEN SR1 | the clause in a strongly-typed group | COBOL1708 | refused | COBOL9097 |

**Lead 1 (fixed).** The stages are part of the statement, not of the exception check: §2023:14.9.50.4 GR5 to GR10 describe them with
no reference to whether an EC-VALIDATE exception is enabled, and the enabling only decides whether a failure raises. So when a
condition of the operand activates a function (`BoundValidate.Activates`), the emitter runs every stage that has a condition,
checking on or off. Pinned by `conformance:cases/14.9.50-VALIDATE/pb5577-validate-activates-checking-off`.

**Lead 2 (no defect).** §2023:13.18.31.4 GR3 (§2002:13.16.29.3 GR3): "Condition-1 is evaluated at the beginning of the execution of
the relation validation stage". The relation stage changes no data: it only evaluates conditions and sets indicators. So
evaluating each element's condition-1 in the walk order of §2023:14.9.50.4 GR6 reads the same values as evaluating all of them
first. The only observable difference would be in which elements' conditions run, and there §2023:14.9.50.4 GR5 rules: "a data item
that is invalid on content does not undergo a relation check", so an element that failed an earlier stage has no condition-1 to
evaluate. The probe agrees at both editions.

**PRESENT WHEN format 2 (built).** §2023:13.18.41.4 GR5: "Condition-2 is evaluated at the beginning of the execution of the format
validation stage", and if it is false the subject and everything subordinate to it "are not processed at this and all subsequent
stages" (GR5 b). The binder wraps the entry's steps and its subordinates' in a `ValidatePresent` step. The emitter evaluates
condition-2 once in stage one, per occurrence for a table element, records the answer, and reads that record in every later stage.
Condition-2 is bound per statement through `BindWhen`, so it reads the default values stage one sets, as Annex D.22.8.2's
`IN-TYPE` does. SR1 (§2023:13.18.41.3 SR1) refuses a strongly-typed group item or one subordinate to it, a type declaration's own
entries included (COBOL9097). The declined golden `declined-validate-present-when` is deleted and retired from its rows through
`record_verdicts.py`; the new witnesses are `pb5577-validate-present-when`, `pb5577-present-when-strong-group` and
`pb5577-present-when-below-2002`.

Still owed in S4: the VARYING validation leg, the held inner ODO count and per-occurrence indicators (GR7 c), RECORD VARYING padding
(GR8), and the edited-picture format check. S5 (VALIDATE-STATUS) follows.
