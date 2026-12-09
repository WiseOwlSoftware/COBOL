## Entry 4570 — 2026-12-09 06:04 PST — A TYPE-described record of a shared area compiles; class files meet the external-connector rules; five 1985 citations corrected (PB5761, PB6472, PB6678)

Wave 20262282 group A, three notes on one branch (carried with PB3231's train, `train-20261203T063317Z`).

**PB5761: the implicit record areas are linked over the composed records.** Re-probed first: `01 CP TYPE PTR-T.` under an output
CD, and the same record as a second FD record, were refused COBOL0899 at 2002 and 2023 while `USAGE POINTER` compiled. The cause was
an ordering one. The FD and SD arms (`BindFileSection`), the SAME RECORD AREA arm (`BindIoControl`) and the CD arm (`BindEntry`) each
linked a shared area's records while the section bound, asking `FileModel.IsOutOfLineRecord` of each record; a TYPE or SAME AS clause
composes the record only in `ExpandTypesPass` (§2023:13.18.57.4 GR1, §2023:13.18.49.4 GR1), so the TYPE-described pointer had no
category yet, was linked into the character class and was staged COBOL0899 by `ClassifyRedefinesClassesPass`. The fix is one pass,
`LinkImplicitRecordAreasPass`, right after `ExpandTypesPass`: FD and SD records, then each record-area SAME clause over the settled
anchors, then each CD. The sweep found every arm broken on the pre-fix build and running after it: the CD, FD and SD arms, the
SAME RECORD AREA arm, a SAME AS pointer record and a TYPE group holding a dynamic-length item. Goldens:
`g2-allocate-restricted-cd-record` (2002), `pb5761_typed_pointer_records` (2002: FD, SD, SAME RECORD AREA, with a WRITE and READ of
the character record), `pb5761_composed_out_of_line_records` (2014), and the refusal `pb5761_typed_pointer_record_below_2002` (85,
COBOL0900). `2002-SR-14.8.3.2-4` is CONFORMS (2002 GAP 1020 to 1019); `GR-13.18.33.4-3` and `GR-12.4.6.4.4-2` gain the witnesses.
`docs/FILES_DESIGN.md` D27 names the pass.

**PB6472: `ExternalFileConnectorRules.Check` reads the classes' files.** A program describing external `EF` SEQUENTIAL beside a class
OBJECT describing it RELATIVE compiled clean, while the same two programs were refused COBOL6847 (§2023:12.4.5.3 GR1 binds "all file
control entries in the run unit that reference this file connector"). `Check` and `ShareAdvancing` now read one enumeration,
`Connectors` (the programs' files and each class's OBJECT and FACTORY files). Refusals `pb6472-external-object-organization-differs`
and `pb6472-external-factory-organization-differs` (2002, 2014, 2023) witness `GR-12.4.5.3-1`.

**PB6678: the hand 1985 citations that differ from the rule chain.** `rule_chains.py --list` printed 15 pairs. Three were wrong: the
LINE-COUNTER receiving rule and the CLASS clause's THROUGH run now cite by chain (§1985:XIII.3.5.6 SR2, §1985:VI.4.5.4 GR10), and the
CONTROL operand under OCCURS cites the SR1 plus §1985:III.2 composite, since SR1 says nothing of OCCURS. The descriptors' `Rule1985`
follow (COBOL2197, COBOL1671), as the edition citation net requires. The LINAGE-COUNTER message held its closing parenthesis inside
the 1985 arm, so at 2002 and later it ended unclosed; a new drift test checks every receiving-form message's parentheses at every
edition. The other twelve are judgments: each 1985 arm cites an unnumbered paragraph or a composite that states the rule, and no
lineage record was wrong. `--list` now prints 13.

**Self-review.** Architecture: the linking is one pass with one responsibility, and each binder keeps its own arm. Code: every
§ written into code, goldens and notes was checked with `cite.py --check`. Performance: one walk of a unit's files and CDs per
unit. Duplication: one connector enumeration replaces two copies.

**Targeted tests.** Unit (ImplicitRecordRedefinition, Communication, SAME, Redefines, BindPipeline, External, TypeExpansion):
`Passed! - Failed: 0, Passed: 77`. Unit (ReceivingOperandFormDriftTests, SpecialNames, ReportControl, RuleChain): `Passed! - Failed:
0, Passed: 43`. Conformance (13.18.33, SAME, CD, ALLOCATE, TYPE): `Passed! - Failed: 0, Passed: 316`. Conformance (file I/O
folders): `Passed! - Failed: 0, Passed: 1110`. Conformance (report, SPECIAL-NAMES, LINAGE, file control, external):
`Passed! - Failed: 0, Passed: 1273`. `rule_chains.py --check`: `=== RULE CHAINS: GREEN ===`.

