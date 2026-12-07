## Entry 4454 — 2026-12-06 12:35 PST — The NUMVAL family's 2002 limits, INTEGER inside the 2014 equivalent expressions, and the written ROUNDED phrase under ARITHMETIC IS STANDARD; Diagnostics cite the rule of the edition compiled at: every edition-pinned citation PB6219 named, and a drift test that fails a call passing another edition's rule; PB2410: the parser grammar regroups by division; the core is the compilation-group skeleton; PB6285, PB6287: OperandText keeps the operand text; the record area, the storage codec and DISPLAY's device form get their own types, and the windowed decode is written once; Four unlanded branches replayed onto one tree: the NUMVAL/STANDARD group, the edition-pinned citations, the grammar regroup and the OperandText extract

### The NUMVAL family's 2002 limits, INTEGER inside the 2014 equivalent expressions, and the written ROUNDED phrase under ARITHMETIC IS STANDARD

Wave 20262141, group B (compile-time and standard arithmetic). Five of the group's seven notes land here; PB5648 (native arithmetic
in effect for binary and float operands under ARITHMETIC IS STANDARD) and PB6042 (a NaN argument's EC-DATA-NOT-FINITE at its
reference) are each their own mechanism and go to a fresh agent.

**PB5718.** At `--std 2002` and `--std 2014` under ARITHMETIC IS STANDARD, TEST-NUMVAL, TEST-NUMVAL-C and TEST-NUMVAL-F of a
32-digit argument printed 0 and NUMVAL returned the value. `ArithmeticModes.NumvalDigitCap(Standard)` was 34, STANDARD-DECIMAL's,
on the reasoning that the mode runs on the same decimal carrier. The text says otherwise in both editions that have the mode:
§2002:15.54.2 AR1 "digit is a string of one to 31 digits" for every mode, and §2014:15.86.3 RV1 NOTE 2 "If either standard
arithmetic or native arithmetic is in effect, because the character in error for an argument that is greater than 31 digits is
the 32nd digit". The row is now 31; the TEST- functions report the 32nd digit and NUMVAL raises EC-ARGUMENT-FUNCTION. The golden
`pb256_test_numval_mode_flags`, which pinned the 34, was re-derived.

**PB5719.** `NvfScan` took four exponent digits at every edition; 2002 has three (§2002:15.56.2 AR1, §2002:15.77.3 RV1 NOTE 2),
so TEST-NUMVAL-F ("1.5E+1234") is 9 there. The sibling on the way: TEST-NUMVAL-F's magnitude leg was keyed on `digitCap == 34`,
so 2014 ARITHMETIC IS STANDARD measured a magnitude against the standard-decimal item's 10^6145 where §2014:15.88.3 RV1 NOTE 6
names the standard intermediate data item's capacity, 10^1000 − 10^968 (§2014:8.8.1.3.1.1): "15E+999" printed 0, not 5. The scan
now takes the exponent width (`DialectBehavior.NumvalFExponentRules`, VCR row 7.141) and the capacity
(`ArithmeticModes.NumvalFCapacityExponent`: none native or at 2002, 999 standard from 2014, 6144 standard-decimal) as parameters.

**PB6069.** At 2014 the equivalent expressions of MOD (§2014:15.60.3 RV1) and INTEGER-PART (§2014:15.45.3 RV1, which REM and
FRACTION-PART name) contain FUNCTION INTEGER, whose standard intermediate argument §2014:8.8.1.3.1.3.1 situation 2 rounds to 31
digits (VCR row 7.81). The bodies floored the unrounded quotient: MOD (-(10^32 − 3), 3) was -1 where the expression gives -7, and
INTEGER-PART (1 / 3 * 3) 0 where it gives 1. `DecArithmetic` now carries the INTEGER argument rounding and spells INTEGER and
INTEGER-PART (`Integer`, `IntegerPart`); the earlier 2014 golden that pinned INTEGER-PART 0 read only the outer argument and was
re-derived. The note's FACTORIAL arm did not reproduce: on the base build it raises EC-ARGUMENT-FUNCTION with checking on.

**PB5655.** Adjudicated, no code change: the 2014 compile-time arithmetic runs "as if" standard-decimal, whose normative default
is NEAREST-AWAY-FROM-ZERO (§2014:11.9.9.2 GR4a); the informative §2014:D.16.1 says TRUNCATION "is also the default for
standard-binary and standard-decimal arithmetic", which contradicts both rules it summarizes. The determination is in
DOC-A.1-29 and the 2014 citation in `CompileTimeArithmetic.StandardDecimal`.

**PB5575 (closed).** `SidiAtTransfer` read "no ROUNDED phrase" off the receiver's mode, so `ROUNDED MODE IS TRUNCATION` took the
31-digit rounding §2014:8.8.1.3.1.3.4 situation 3 gives only a resultant "for which the ROUNDED phrase has not been specified":
`COMPUTE R ROUNDED MODE IS TRUNCATION = 1 / 3 * 3` into V9(5) stored .00000 with a size error. `Receiver` and `BoundCorresponding`
now carry `Rounded`, and `ReceiverContext.Of` takes it. The note's 15 argument rows each got a leg in
`15.2@2002-ARGUMENTS/pb5575-std-arith-argument-rules`, built so that the exact and the 32-digit value fall on opposite sides of the
rule (B * 100 + 9 − B * 100 is 0, exactly 9).

**Rows.** 23 rows of the 2002 inventory recorded CONFORMS (batches `pb5718-pb5719-numval-2002`, GAP 1173 to 1165, and
`pb5575-std-arith-argument-rules-2002`, 1165 to 1150).

**Self-review** (architecture, code, performance, duplication): the edition and mode facts each have one table
(`ArithmeticModes`, `DialectBehaviors`) and the emitter only names them; no allocation was added to a hot path. Found and
registered rather than fixed: `ReportWriterEmitter.TransferImage` reads a SUM clause's ROUNDED phrase off its mode, the same
mode-as-phrase mistake in the report writer.

### Diagnostics cite the rule of the edition compiled at: every edition-pinned citation PB6219 named, and a drift test that fails a call passing another edition's rule

Wave 20262179 group A, one root (PB6219, the PB4950 rule): a diagnostic at one `--std` cited a rule of another edition because a call
wrote that rule as the argument for the edition in force.

**What the re-probes showed** (`run_probe.py`, each at 85, 2002, 2014 and 2023, on this branch's build). Before the change every site
printed its 2023 rule at every edition: `UniqueReferenceRule.Citation` (COBOL1639 at 2002 and 2014 printed `§2023:8.4.2.1`), the
RAISING phrase's COBOL0858 (`ISO §2023:14.2.2 SR7`), COBOL4211's `; GR1 b) 2.` and COBOL0717's `Table 13` (2002 and 2014 number the
exception-name table 14 and state the exception-object rule in EXIT PROGRAM's GR3 b), the REPOSITORY EXPANDS phrase's COBOL2240, `DataBinder`'s subscript rule, the PADDING CHARACTER external-file rule (`§2002:12.3.4.3 GR1h` printed at 2014 and 2023, where the clause was
removed), and PERFORM VARYING's SR5 b)/c) (the R2 finding: the 2023 text printed at `--std 85`, whose SR8 b/c states them).

**The fix, at the ONE mechanism (`EditionInfo`'s citation family).** Each site now passes each edition its own rule, derived and
`cite.py --check`ed per edition: `OoExpansion.ExpandsCitations` (SR4/SR7, GR1/GR5/GR8, §9.3.12/§9.3.13, the scope and the user-defined
words, in §2002:12.2.7.2/.3, §2014:12.3.7.2/.3 and §2023:12.3.8.3/.4), `UniqueReferenceRule.Citation` (§2002:8.4.1, §2014:8.4.1),
`EcRaiseSite.CurrentExceptionObjectRule` and `RaisingNotSpecifiedTable`, `RaisingPhrase`'s four messages (§2002:14.1.2, §2014:14.2.2),
`DataBinder` (§2002:8.4.1.2.2 SR2, §2014:8.4.1.2.2 SR2) and `ControlFlowBinder.CheckVaryingOperandRules` (`Sr` takes its 1985 rule as
a required parameter; SR5 b/c cite §1985:VI.6.21.3 SR8b/SR8c). The drift test's scan found 33 more calls than the note listed: a
COBOL-85 argument holding a `§2002:` rule (the PB6175 spelling by hand) moved to `CiteFrom2002` / `CiteRuleFrom2002`, a rule COBOL-2014
introduced to `CiteRuleFrom2014` (new `CiteFrom2014` beside it), and the PADDING CHARACTER and communication-facility rules, which
COBOL-2014 removed, to the new `CiteRuleRemoved2014(y1985, y2002, removedIn2014)` (`CiteRemoved2014`), which prints the 2014 text that
records the removal (`§2014:E.2 item 19`) at 2014 and 2023 instead of the 2002 rule as though it still governed.

**The net.** `CiteRuleArgumentDriftTests.NoCiteCall_PassesAnotherEditionsRuleAsAnEditionText` (RepoDrift) reads every `Cite`, `CiteRule`,
`CiteFrom*`, `CiteRule*` and `CiteRuleRemoved2014` call in `src/` and fails when a constant citation written for an edition begins with
another edition's prefix (named arguments by name); a 19-row theory pins the scan itself. The open 2002/2014 sweep ratchet
(`edition-citation-sweep.json`) lost the five codes the manifest no longer offends (COBOL0851, 0858, 2121, 2240, 4250); PB5922's own
omissions (a call with no `y2002`/`y2014` argument) are untouched. `EditionPinnedCitationTests` renders the changed messages at each
edition; `ParameterizedClassTests` now pin the 2002 rule at `--std 2002`, the default of its `ErrorsOf`.

**Rows.** None re-verdicted (`closes_rows: []`, the note says why). **Self-review.** Architecture: one helper per rule family, no
second spelling of a rule. Full code: every new citation was `cite.py --check`ed against its edition's text; the two GR numbers of
EXIT PROGRAM and GOBACK are the edition's own. Performance: strings built on refusal paths only. Duplication: the five
`CiteRule*` spellings share `Cite`. **Gate (run 000003-20261128T071935Z, after a red on the CITATIONS audit and one on four ParameterizedClassTests that pinned the 2023 text at 2002, both fixed):** `=== BUILD-LOCAL GATE: GREEN — Conformance 29,507/29,507 ran · Unit up to date (43,107 cases) · RepoDrift 278/278 ran · Characterization 37 ===`. The 16 EditionPinnedCitationTests rows are `Passed` in that run's `Conformance.trx`.

### PB2410: the parser grammar regroups by division; the core is the compilation-group skeleton

**The mechanism.** `CobolParserCore.g4` held 175 rules: the compilation-group skeleton, then the identification
division, the environment division, the procedure division and its nucleus statements, and, among the statements,
the identifier rules every fragment uses. DESIGN-architecture-review §8.4's target puts a rule in the fragment of the
clause or statement whose general format defines it, so the spec-grammar audit's clause → rule address equals the
clause → fragment layout. The core is now the five skeleton rules (`compilationUnit`, `compilationGroup`,
`programUnit`, `nestedProgram`, `endProgramHeader`) and the import list. Three fragments are new:
`CobolIdentification.g4` (34 rules), `CobolEnvironment.g4` (20 rules plus the SPECIAL-NAMES fragment, since §2023:12.3.1
lists SPECIAL-NAMES as a configuration-section paragraph; `CobolSpecialNames.g4` is gone) and `CobolProcedure.g4`
(92 rules). The 24 identifier rules (`dataReference` through `selfAndSuper`) went to `CobolExpressions.g4`, beside the
function-identifier it already held. The design's list of `CobolProcedure`'s contents did not name them, so §8.4 now
records where they went.

**The cut.** A scripted cut (scratch `w20262196a/split_grammar.py`) split the core into chunks, each a rule plus the
comments and blank lines before it. It asserted that the chunks reassemble to the source byte for byte, and wrote each
chunk to its fragment by rule name. No rule body changed. Only the comments that named a file a rule has left were
edited: the CobolOO, CobolData, CobolLexer and CobolParserCoreBase references, one cross-file "see" pointer, and the
OO header.

**The oracle.** `python scripts/arch/compare_oracle.py --parse --jobs 8` against base 8d53f124bf87:
`=== PARSE-ORACLE: IDENTICAL — 23835 cases (baseline 8d53f124bf87, new 8d53f124bf87-dirty) ===`. The build was 0
warnings and 0 errors, and ANTLR reported no diagnostic. The import list now spans two lines.
`GrammarRuleUniquenessDriftTests`, which landed with PB2292, is the drift assertion that no rule name is defined in two
files, so the import order decides nothing.

**The callers.** Six tests read one named grammar file, and each now reads the fragment its rules live in:
EditionReadDriftTests' recorded sites, DeclinedFacilityOperand, Table12StatementName, ScreenFacilityConstruct,
OperandWalkCoverage, and ReceivingOperandForm (which now also reads CobolExpressions, where the receiving forms are).
`gen-grammar-diagrams.ps1` renders every parser fragment by default. Its old list of nine was stale and omitted
CobolDeclined and CobolCommunication. Rendering CobolIdentification found that rr cannot read ANTLR's `~DOT` complement,
so the script draws it as the terminal "~DOT".

**The register.** The inventory rows whose code-location named a moved rule were re-sited through record_verdicts: the
old entry was retired by name and the new one added. 2023 took 138 rows (215 entries, GAP 1 → 1), 2002 took 54 (83,
GAP 1130 → 1130) and 1985 took 140 (237, GAP 0 → 0). `audit_witness_loss.py --check` reported 0 unexcused and 535
retired, GREEN. The landing closes no row (`closes_rows: []`, behavior-neutral).

**Open at the landing.** `code_read_landing.py` refuses the branch. 54 stored 1985 code reads name a rule in
`CobolParserCore.g4` or `CobolSpecialNames.g4`, and the rule now lives elsewhere. The remedy is the re-read
(`code_reads.py plan --edition 1985`, a reader and a refuter, `import --replace`), which needs a reader and refuter
slice that this implementer could not dispatch.

**Self-review.** Architecture: one mechanism, the fragment of each rule. No body moved twice, and the lexer stays one
grammar. Code: the six file-reading tests read exactly the rules they read before, plus CobolExpressions where the
identifier rules went. Performance: the generated parser's rule indices change and its ATN and decisions do not, as the
IDENTICAL oracle shows. Duplication: no rule is defined twice, and GrammarRuleUniqueness holds that.

**Targeted tests.** Unit, the whole project: `Passed! - Failed: 0, Passed: 43335`. RepoDrift: `Passed! - Failed:
0, Passed: 261`. Self-tests audit_grammar_optional_words and grammar_source: GREEN. semgrep verify: PASS. `work.py
check`: 5444 well-formed.

### PB6285, PB6287: OperandText keeps the operand text; the record area, the storage codec and DISPLAY's device form get their own types, and the windowed decode is written once

Two R2 findings of the PB1754 architecture review, one root: `CodeGen/Emit/OperandText.cs` (census R0-0065, 957 lines).

**PB6285 (extract).** OperandText held four reasons to change: the operand character text that MOVE, the relations, STRING
and INSPECT read; the record-area channel that only the input-output, sort, messaging, communication and debug emitters
call; the storage-representation codec shared by CALL and INVOKE crossings, CONVERT and the group MOVE; and DISPLAY's
`--numeric-display` device form. Re-read on this tree (dfbb5e33e2), the four were exactly as the finding described, so the
split followed its target. `RecordAreaImage` (`Of`, `Extents`, `SendImage`, `SendExtents`, `CurrentRecord`,
`CurrentRecordLength`, with `AreaUse` now a top-level enum) holds the file-section rules (§2023:13.18.43.4 GR16, D-FRA, D-DL3).
`StorageImage` (`Of`, `OfCounterRegister`, `GroupMoveSender`, `Converter`, `IfDiffers`, `CarrierDiffersFromStorage`,
`RepresentationDiffersFromText`) holds the codec. `DisplayDeviceText.Of` sits beside `FunctionDeviceText` as the one home of
§2023:14.9.11.4 GR1's device form. It reaches the field text through `OperandText.FieldDeviceImage`, the one entry that sets
the device flag, so the option still has one reader. OperandText keeps `AsString` and its two visitors,
`AsTransferString`, the 1985 comparison temporaries and the field text. Every caller changed in the same change, with no
forwarders: 21 source files, 13 docs, the R0-0065 row of DESIGN-architecture-review §8.3, and the tolerated architecture
edge `OperandText -> IntrinsicArgumentRules`, which moved to `StorageImage` with the codec. The drift tests that read
OperandText.cs by path now read the file that holds the rule: RecordAreaUse, Gr4GroupDecision, GroupMoveSenderChannel,
NationalUnit, NumericDisplayForm and VariableLengthBoundary.

Seventeen inventory rows (eleven in 2023, one in 2002, five in 1985) cited a moved member as `OperandText.cs#<member>`.
record_verdicts batches re-sited them: the old location was retired with its reason, the new one added, and the notes'
prose renamed. No verdict changed, and the GAP did not move (2023 0 -> 0, 2002 1127 -> 1127, 1985 0 -> 0). The 1985 code
reads that cite `OperandText.cs#AsDeviceString` or `#NonElementaryMoveSender` are evidence at their pin and now appear in
`code_reads.py plan`'s re-read group, which is informational and never red.

**PB6287 (unify).** The windowed numeric decode was written three times: `NumericRenderer.WindowedNum`,
`NumericRenderer.FloatCarrierRead` and `OperandText.NonTextBytes` each chose the float, unsigned-16-byte or signed lane. The
copies differed only in the float carrier: arithmetic widens to binary64, while a content copy or its text keeps a binary32
item's own carrier. `WindowedNum` now takes that intent as a `WindowedRead` (`Arithmetic`, `Content`). `FloatCarrierRead` and
`NonTextBytes` ask it and only format the `NumX` it returns. `NumericImageDecodeSiteDriftTests` no longer admits
OperandText.cs as a decode site, and its new `TheTextAndContentReads_AskTheOneWindowedReader` pins both readers to the one
reader.

**Neutrality.** `python scripts/arch/compare_oracle.py --no-build`:
`=== ARCH-ORACLE: IDENTICAL — 23858 cases (baseline dfbb5e33e2ab, new 915ee10d9321-dirty) ===`. The only uncommitted
files at the capture were docs and notes.

**Self-review.** Architecture: one job per type. OperandText -> RecordAreaImage (the current-record operand's text is the
record area's image) -> StorageImage -> OperandText (the group-move sender's fallthrough is the operand text) is a cycle
of static helpers in one namespace, and both edges are rules about one operand, so it stays. Code: each moved body is
byte-identical apart from its callers' names, which the oracle confirms. Performance: no new allocation; the intent is an
enum. Duplication: the lane choice now exists once.

**Targeted tests.** Unit drift filter: `Passed! - Failed: 0, Passed: 30723`. RepoDrift: `Failed: 1, Passed: 269` (the
architecture edge above), then `ArchitectureEdgesDriftTests` `Passed! - Failed: 0, Passed: 6`. Characterization guard:
`Passed! - Failed: 0, Passed: 5`. Audits: `work.py check` well-formed, `generate.py --check` GREEN, `semgrep/verify.py`
PASS, `audit_annex_a1.py --check` no findings, `code_reads.py --check` GREEN, `audit_witness_loss.py --check` GREEN.

### Four unlanded branches replayed onto one tree: the NUMVAL/STANDARD group, the edition-pinned citations, the grammar regroup and the OperandText extract

Wave 20262221 group A finished four predecessors that were SPLIT or held by a review finding: w20262141b (PB5575, PB5655, PB5718, PB5719,
PB6069), w20262179a (PB6219), w20262196a (PB2410) and w20262213a (PB6285, PB6287). Each branch's own commits were cherry-picked onto
ecfe312f6d; their entries beside this one describe the mechanisms. This entry is the replay.

**Conflicts.** Main had added DialectBehavior members 62-77 and VCR rows 7.118-7.133 since the NUMVAL branch was cut (77 and 7.133,
PB5612's SORT/MERGE disposition, arrived at the finisher's merge of f6c9b6da28), so its `NumvalFExponentRules` became member 78
and VCR row 7.134 (the note, the 2002 inventory row and `compiler-facts.json` follow); main took 78-84 and 7.134-7.140 before
this branch landed (the merge of 371f0fc214), so it is member 85 and VCR row 7.141.
`IntrinsicRenderer` had moved to the `IntrinsicBody` enum and COBOL names; the branch's `ExponentDigitsFlag`, `CapacityExponentFlag` and
INTEGER-PART's arithmetic argument were re-applied on main's form. The PB6219 sites in `SymbolTable.ClassNames.cs` were re-applied where
main moved them (`ObjectClassNames`, `OoNameResolution`), and the PB2410 grammar move carried main's three comment renames into the new
fragments and re-sited three inventory rows main had edited. The branch's runtime-major bump and API sort were regenerated, not replayed:
`abi_pin.py bump --runtime-major` (the replayed tree drops three shipped signatures) and `public_api_baselines.py --write`.

**Train reds answered.** Trains 20261129T061915Z and 20261130T044546Z-b2 were RED at CITATIONS: three citations the moves carried into new
files spelled a list item with a parenthesis designator the citation parser cannot read. They are now §2023:8.3.5 SR1/SR2,
§2023:14.9.18.3 SR4a/SR4c with §2023:14.9.14.3 SR5a/SR5c, and §2023:15.2 GR4-GR5, each checked with `cite.py`; the cite-resolve
baseline lost its stale entries (1860 to 1856).

**Review finding R1-1 (PB6219).** The RAISING phrase's 2002 citation read `§2002:14.1.2 SR7–SR8`, with a comment that 2002 states no
interface-name rule. §2002:14.1.2 SR9 states it ("Interface-name-1 shall be the name of an interface specified in the REPOSITORY
paragraph"), so the citation is SR7–SR9 at every edition and the comment says so. Probe: `PROCEDURE DIVISION RAISING NOSUCHNAME` at
`--std 2002` prints `(ISO §2002:14.1.2 SR7–SR9 / ISO §2002:8.4.5.3)`; a 2002 `RAISING` of a REPOSITORY interface compiles and runs.
`EditionPinnedCitationTests.ProcedureHeaderRaisingUnknownName_CitesSr7ThroughSr9` pins the three editions.

**Sibling sweep.** PB6219's drift test, run on the replayed tree, found three calls main gained after that branch was cut
(`DeclarationFact`'s CAPACITY and TYPEDEF citations, `IntrinsicBinder`'s IN-ARITHMETIC-RANGE citation). Each now uses its introducing
edition's helper, with the same output wherever the edition gate admits the construct. The two-arm ratchet went from 667 to 662.

**Not done here.** PB2410 moves grammar rules that 61 stored 1985 code reads name, so `code_read_landing.py` refuses the landing until a
reader and a refuter re-read those rows (`code_reads.py plan --edition 1985`, then `import --replace`).

