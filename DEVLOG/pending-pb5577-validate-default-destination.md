## PB5577 S2: the VALIDATE statement's DEFAULT and DESTINATION clauses and stage two

**Re-probe.** At the base, every DEFAULT and DESTINATION clause drew COBOL1708 (`dest1.cob`, EXIT 65). §2002:3.1.1 makes the VALIDATE
facility a required element at 2002, so a conforming 2002 program was refused. After the fix the same probe prints
`[000][NONE][42][77]`, the values §2002:13.16.16.3 GR1 to GR4 and §2002:13.16.17.3 GR2 to GR4 give.

**Mechanism.** The clauses are captured with their entry in the data phase (`ClauseFacts`). Their operands are resolved in the
procedure phase, where `ValidateBinder.ScreenClauses` asks each entry's syntax rules once:
- DEFAULT SR1 and DESTINATION SR3 are COBOL9097.
- DEFAULT SR2 and DESTINATION SR1 are the MOVE statement's own screen.
- A constant-name stands for literal-1 (§2023:13.10.3 SR2). The `ConstantNameLiteralPositionDriftTests` slot is now witnessed.

Each VALIDATE statement binds a stage two over its operand's elements:
- a default temporary per DESTINATION element, filled at stage one by MOVE or by an implicit INITIALIZE;
- the GR1 circumstance per occurrence, or GR4's wider one for DEFAULT NONE;
- one MOVE per receiver.

The emitter runs stage two whatever checking is enabled, and holds a top-level table's occurrence count before stage one (GR7 c).

GR9 and GR10 are COBOL9098, through `StorageExtent.SameStorageLine`, moved there unchanged from `ReportWriterBinder`, so the USE
BEFORE REPORTING restriction and VALIDATE share one overlap answer.

**Sibling found and fixed.** A DEFAULT written twice in one entry compiled. The clause-cardinality row treated the whole
validation-clauses meta-term as repeatable. `ClauseFigure.MetaTerms` now counts the sub-figure's clauses as elements of the entry
(COBOL2423), and `ClauseCardinalityDriftTests` reads them.

**Goldens.**
- `cases/13.18.18-DESTINATION/pb5577-validate-default-destination` (2002, 2014, 2023). It covers elementary defaults, NONE, an
  alphanumeric group, a group with a numeric item, a national group, an ODO table whose DESTINATION writes its own DEPENDING item, and
  a constant-name DEFAULT.
- Refusals: COBOL9097 (pointer subject, global subject), COBOL0819 (an invalid implicit MOVE), COBOL2423 (DEFAULT twice), COBOL9098
  (GR9, GR10), and COBOL0900 for DESTINATION at 85.
- The declined goldens for the two clauses are deleted. The construct row `validation-clauses-2002` now samples the still-declined
  CLASS clause.

**Rows.** The 17 rows of 13.18.17 and 13.18.18 and GR-14.9.50.4-9/-10 are re-witnessed by record_verdicts (19 rows changed, GAP 0 → 0).
SR-14.9.49.3-11 follows the moved method. The verdicts stay DOCUMENTED-NON-SUPPORT while A.4.14 is Not claimed.

**Self-review.**
- DEFAULT NONE first used GR1's circumstance. The golden's NONE group caught it: `[  ]` where the spec gives `[..]`.
- The SR1 message cited only later editions at 2014. Each message now cites the rule of the edition in force.
- A hand throw arm over the default store became two typed fields.
- StatementBinder read ClauseFacts across a layer, so it now calls the screen unconditionally.

**Targeted tests.**
- Conformance (VALIDATE, declined, editions, report-writer USE): `Passed! - Failed: 0, Passed: 1414`.
- RepoDrift: `Passed! - Failed: 0, Passed: 280`.
- Unit, whole project: `Failed: 2, Passed: 44155`. Both reds were NONE read as a spelling; it now goes through `CobolWords.Is`, so a
  >>COBOL-WORDS synonym counts (§2023:7.3.10.4 GR2). The drift classes the change reached, re-run: `Passed! - Failed: 0, Passed: 118`
  and `Passed! - Failed: 0, Passed: 113`.
- `python scripts/semgrep/verify.py`: PASS, no rule count grew.

**Review round 1 (finisher, 2026-12-05).** The clause operands now resolve in the scope of the source element that declares the entry
(`DataBinder.EnterScopeOf`): a method's DESTINATION B had been refused COBOL1639. A contained program validating its container's GLOBAL
record had skipped stage two silently; it now takes the container's clauses (`InheritedGlobals.ValidationClauses`), and an operand a
nearer declaration hides there is a recorded COBOL7363 refusal (kb/Work PB5577/2026-12-05-finisher-review-r1.md). GR9 and GR10 compare
the operand and the clause's item as subscripted (`StorageExtent.CertainlyOverlap`), so `VALIDATE ENT(2)` with `DESTINATION B OF ENT(1)`
compiles. DESTINATION SR3 asks the subscripts' names. Method lookups by name all go through `MethodRoster` (`FindOwn`, `FindInherited`).
Targeted runs: Conformance `Passed! - Failed: 0, Passed: 437`; Unit `Passed! - Failed: 0, Passed: 94`.

**Review round 2 (finisher, 2026-12-05).** R2-1: a contained program validating its container's GLOBAL record looked the clauses'
operands up in its own scope, so a container's local DEFAULT item (legal: §2002:13.16.16.2 has no global-name rule) was a false COBOL1639,
and a name the contained program re-declares was the recorded COBOL7363 refusal. The declaring program's clause screen now binds each
GLOBAL entry's operands once, in its own scope (`ValidationClauseBindings`), every contained program moves through those bound operands,
and their roots are bridged and placed there (`DataBinder.GlobalOperandRoots`, which also carries a GLOBAL file's clause operands). The
COBOL7363 refusal is gone; `pb5577-destination-contained-hidden` now prints the container's B. The one refusal left is an operand that
evaluates a function at each use (COBOL7363, kb/Work PB5577/2026-12-05-finisher-review-r2.md).
