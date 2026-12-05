## Entry 4393 — 2026-12-04 23:15 PST — PB5580: multiple class inheritance by the copy model; COBOL0849 retired; PB5577 S2: the VALIDATE statement's DEFAULT and DESTINATION clauses and stage two

### PB5580: multiple class inheritance by the copy model; COBOL0849 retired

Wave 20262297 group B. §2002:3.1 makes only the communication facility optional, so at 2002 multiple CLASS inheritance is
mandatory, and the compiler refused every multi-superclass class with COBOL0849 (the Annex A.4.10 item 1 decline).

**Re-probe (before).** diamond.cob, mi_final.cob and mi_factory_impl.cob (scratch w20262297b/p) each exited 65 with
COBOL0849 at `--std 2002`.

**Mechanism 1, the links and the one linearization.** `OoClassSymbol.Base` became `Superclasses` (INHERITS order, `Base` the
first); `Lineage()` is depth-first, left to right, each class once (§2002:9.3.5 item L2.2; §2023:9.3.6). Every walk that
followed `Base` (method lookup, `FindInheritedMethod`, roster marking, property screens, the RETURNING reach, the repository
provider, the cycle walk) reads it. `OoClassTable` links every written name, keeps SR7 on the written names, cuts a cycle
through any superclass, and marks the carried classes.

**Mechanism 2, the copy model.** The C# class derives from the first superclass; every other lineage class the first
lineage lacks is re-emitted from its own bound unit as `__COPY_{k}_<CLASS>` stacked above it (`OoEmitter.EmitCopy`), so one
copy of each inherited class's data exists (§2002:11.2.3 GR4). A carried class emits `__CLASSIF_`/`__FACTORYIF_`
interfaces, and an object reference of it is typed by the interface (`ObjectRefDescriptor.Carried`).

**Mechanism 3, the rules.** §2023:11.3.3 SR6 and §2002:11.2.2 SR7 (COBOL2791, `ValidateMultipleInheritance`);
§2023:8.4.3.8.3 SR5, a bare SUPER, COBOL8990; qualified SUPER over every superclass. Two shapes are not built and are
refused by decision (kb/Work/PB5580/2026-12-03-decision-copy-model-limits.md): BASE or an imported class off the first
lineage (COBOL8989) and a SUPER the first lineage shadows (COBOL8991).

**After.** diamond prints A-M1-FINAL, mi_final A-M1/Z-MZ, mi_factory_impl FA-FACTORY-SPEAKS; the rich probe's 17 lines
match the spec-derived expectation at 2002 and 2023.

**Goldens.** `cases/11.2@2002-CLASS-ID-PARAGRAPH/pb5580_multiple_inheritance` (2002) and `cases/11.3-CLASS-ID/oo-inherits-diamond`
(2002-2023, replacing the wiseowl refusal); refusals pb5580-final-inherited-twice, pb5580-inherited-prototypes-conflict,
wiseowl pb5580-inherited-copy-unavailable and pb5580-super-through-copy; oo-multi-base-super now expects COBOL8990 and
oo-multi-base-inherits is the 85 refusal (COBOL0900).

**Rows.** 2002: ten closed, two PARTIAL (2002-GR-11.2.3-2, 2002-GR-8.4.2.8.3-4), GAP 1020 → 1011; PB5580 is `half`.
2023: GR-11.3.4-4, SR-11.3.3-7 and SR-8.4.3.8.3-5 DOCUMENTED-NON-SUPPORT → CONFORMS, notes restated on four more; the
`oo-optional-items-only` selector keeps item 3 alone. GAP 0 → 0.

**Replay onto main (wave 20262322, group A).** The first branch did not land: its train (20261203T141038Z) went RED at preflight. Its
commits were cherry-picked onto main (base 8b8025eb9b) and the red was fixed at its root:
- PB6234 had moved `Build` into `OoClassTableBuilder`, so the superclass links, the multi-superclass cycle cut, the carried-class
  marking (COBOL8989) and SR7's screen were ported there, and every inventory row naming the old site was re-pointed.
- The copy model's CLR names (`ClassInterfaceName`, `FactoryInterfaceName`, `CopyClassName`, their prefixes, `OnLastSegment`) are
  classified neutral on the backend contract (BackendContractDriftTests).
- The SR5, SR6 and SR7 messages designate their citation through `EditionInfo.Designated` (StandardDesignationDriftTests).
- The stale `CompilerTemps.ForSelf(string, bool)` entry leaves `string-parameter-members.json`.

Verdicts at the replay head f97c4fe372:
- RepoDrift `Passed! - Failed: 0, Passed: 280`;
- Conformance OO filter `Passed! - Failed: 0, Passed: 802`;
- `=== GATE AUDITS: GREEN`.

### PB5577 S2: the VALIDATE statement's DEFAULT and DESTINATION clauses and stage two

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

