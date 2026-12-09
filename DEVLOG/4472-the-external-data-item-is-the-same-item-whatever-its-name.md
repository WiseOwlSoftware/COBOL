## Entry 4472 — 2026-12-07 01:29 PST — The external data item is the same item whatever its name: the identity is record, offset and width; A paragraph qualified by a duplicated section-name is the one paragraph of that name under any section of that name; 1985 refusals name the 1985 rule: COMPUTE of a non-numeric literal, STRING integer rule number, INSPECT function-identifier, national class mix

### The external data item is the same item whatever its name: the identity is record, offset and width

PB6771. Two programs describing one external relative file whose RELATIVE KEY items occupy the same characters of the same external record under different names (or one of them under a REDEFINES of the record) were refused COBOL1575 at every edition; PB5857 had put the item's own name into the identity and PB5888 only removed the group names between. Re-probe at the dispatched tree: the three refuter probes' shapes (RRN at the positions of REL-KEY; RRN in `01 RD-K REDEFINES EXT-K`) refused, as filed.

Fix at the one place: `ExternalDataItemIdentity` loses its `Item` part (and the name from its length-prefixed `Key`), so `DataItem.ExternalItemIdentity` is (external record, occurrence, character offset, width). The rule: "must reference that same external data item" (§1985:VIII.2.4.4 GR8) with "References to an external object from different programs using separate descriptions of the object are always to the same object" (§1985:II.6.2.2.2) and the entries under an external record agreeing only in record-name and size (§1985:X.4.5.4 GR2); each quotation checked with cite.py. Usage and class stay out of the identity (descriptions may differ; same width, same storage), a decision recorded in the member's documentation. Every caller reads the one value (RELATIVE KEY COBOL1575, FILE STATUS COBOL1573, the PADDING segment of the entry identity, the run-time descriptor the emitter writes), so the sweep of RECORD KEY/FILE STATUS/LINAGE arms is the single change; RECORD KEY already keyed on offset. The two messages and `docs/FILES_DESIGN.md` now say "the same storage whatever the item is named". `ExternalFileConnectorRules.Check` was not edited beyond its two message strings and one comment (the held PB6472 member's logic is untouched).

Goldens: accepted `pb6771-external-relative-key-other-name` and `-redefines` (2023) and their `-85` twins (read prints `B[SECOND-REC] KEY[   2]`); refused `pb6771-external-relative-key-other-width` and `-85` (COBOL1575). Targeted tests: Conformance filter pb6771|pb5857|pb5888 Passed 13/0; RepoDrift BackendContract Passed 13/0; generate.py --check GREEN (11630 tests); semgrep verify PASS. code_read_landing: no stored code read names this change's code.

### A paragraph qualified by a duplicated section-name is the one paragraph of that name under any section of that name

**Re-probe (576df7fcf0, --std 85).** `PERFORM P2 OF S1` and `GO TO P2 OF S1` with two sections named S1 and P2 in only one were refused
COBOL2121, naming the qualifier S1 and telling the user to write the qualifier they had written.

**Fix.** `ProcedureNames.ProcedureNamed` no longer demands that the qualifier identify one section on its own: new
`QualifiedParagraph` collects the paragraphs of that name in every section of the qualifier's name (§1985:IV.4.3.8.1 SRL2.1 tests
the whole reference; §2023:8.4.2.2.3 SR1 words it the same). One is the paragraph; several in one section stay SR7's
`InSectionDuplicate`; several across sections are the new `ProcedureAmbiguityRule.QualifiedParagraph`, which
`StatementValidation.RejectAmbiguousProcedureName` reports as a nonunique paragraph reference (`P2 OF S1`) no qualifier separates.
The COBOL2121 catalog text and CONTROL_FLOW_DESIGN.md state the whole-reference reading.

**Sweep.** PERFORM, PERFORM THRU, GO TO, GO TO DEPENDING, ALTER, SORT INPUT/OUTPUT PROCEDURE (THRU) and USE FOR DEBUGGING ON all resolve
through this one function; each probed accepted at 85, PERFORM/SORT also at 2023 (same rule text, so the edition arms agree).

**Goldens.** `pb6498-perform-...-85`, `pb6498-goto-alter-...-85` (accepted, outputs computed from the rules) and
`pb6498-paragraph-in-both-duplicated-sections-85` (refused at 85/2002/2014/2023 with the new wording). Targeted tests: 6 of 6 pb6498
conformance rows Passed, 325 neighbouring conformance rows and 30 unit drift tests Passed.

### 1985 refusals name the 1985 rule: COMPUTE of a non-numeric literal, STRING integer rule number, INSPECT function-identifier, national class mix

Four refusals at `--std 85` were right to refuse and named the wrong rule (kb/Work PB6851). Re-probed on this tree before the fix.

1. `COMPUTE A = "5"` (also `SPACE`, `ALL "1"`) took the grammar's `booleanExpression` arm and was refused COBOL1511 citing §2023:8.8.2. 1985 has no boolean COMPUTE. `ArithmeticBinder.BindComputeBoolean` now reads a sole nonnumeric-literal right side below COBOL-2002 through `ExpressionBinder.ComputeSoleLiteralOperand` (the former `ComputeZeroOperand`, renamed with its one other caller; `ComputeFormats.SoleNonNumericLiteral` is the shared parse-tree test, `SoleFigurativeZero` is now its ZERO case). The refusal is COBOL0844 citing §1985:VI.6.2.1.
2. COBOL1651 wrote `SR8` in its words beside the §1985:VI.6.25.3 SR6 citation. The rule number the words print is now read from the citation the message prints (`StringUnstringBinder.IntegerRule`, one call naming every edition's rule): §1985:VI.6.25.3 SR6, §2002:14.8.39.2 SR7, §2014:14.9.39.2 SR8, §2023:14.9.43.3 SR8. A first cut kept a parallel `RuleLabel` map (SR6 at 85, SR8 from 2002 on), which printed 2023's number at 2002, where the rule is SR7.
3. COBOL1632 spelled the function `FUNCTIONWHEN-COMPILED` (`GetText()` joins tokens; now `WrittenSource.Of`) and cited 2023's INSPECT rules at 85; it cites §1985:VI.6.18.4 GR6 (REPLACING) and GR18 (CONVERTING, the lineage's chain) at 85. §2023:14.9.22.4 GR7 has no chain in the lineage (recorded NEW), so GR6 is written by hand and was checked with cite.py.
4. COBOL2306 (and its UNSTRING SR3 / INSPECT SR4 siblings, one predicate `AllOrNothingClass.Violated`) cited 2023 at 85. National and boolean classes begin in 2002 and the N literal / PIC N / BIT item is already refused at its own gate (COBOL0900), so the predicate now takes the edition and finds no mix below 2002.

Sibling sweep: grep of hand-written `SR<n>`/`GR<n>` words and `§2023` texts in Binding; the sign-condition operand message (`ConditionBinder`) cited §2023:8.8.4.7.3 at every edition, now §1985:VI.6.3.1.5 at 85. The other hits are already edition-chosen (`Cite`) or reach only 2002+ constructs.

Each edition on its own text (kb/Work PB6488): the branch's first cut added five two-arm `Cite`/`CiteRule` calls, so --std 2002 and 2014 cited the §2023 clause, and its train went red on `TwoArmCiteRatchetDriftTests` (689 against 683). Every new call now names its 2002 and 2014 rules, each checked with cite.py: the INSPECT refusal cites §2002:14.8.21.1 Format 4 / 14.8.21.3 GR19 and Format 2/3 / GR6, §2014:14.9.21.1 Format 4 / 14.9.21.3 GR20 and Format 2/3 / GR7; the sign condition cites §2002:8.8.4.1.6 (no syntax rule; the general format's arithmetic-expression-1) and §2014:8.8.4.1.6.2 SR1. The STRING integer rule's two chain calls became the one `IntegerRule`, so the ratchet's baseline falls to 681.

Tests: `Refusal1985CitationTests` (12, four refusals plus the sign condition at 85, 2023 controls unchanged) passed, with 2002 and 2014 cases for the STRING, INSPECT and sign-condition citations; `StringUnstringOperandScreenTests` asks the 2002 and 2014 rule of SR8; Conformance filtered run 13824 passed, Unit filtered run 31385 passed, 0 failed. No new diagnostic codes.

