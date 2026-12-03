## Entry 4301 — 2026-12-02 21:52 PST — INVOKE: a factory method's profile owner, and COBOL-2002's binding by method-name; An EXIT RAISING ACTIVE-CLASS reference at COBOL-2002, and the report condition of a CANCEL's implicit CLOSE; At --std 2002 with EC-BOUND-SUBSCRIPT checking on, SET of an index outside its table raises and leaves the index unchanged; PB6436: RecordLayoutNotice leaves the runtime's public surface; The FLAG ON/OFF fold and the flag warning are each written once; Wave 20262277 A: four stranded branches carried onto main in one branch, one train red fixed at its root

### INVOKE: a factory method's profile owner, and COBOL-2002's binding by method-name

Wave 20262141, group C (kb/Work PB5686, PB6071, PB5610, PB5580), one root file, `OoEmitter.cs`.

**PB5610 (landed).** `INVOKE SELF "FBUMP" USING FD1` inside a factory method, with `FD1` factory working-storage, failed the backend compile (`CS0117: 'OOFWC' does not contain a definition for '_P_100001'`). The BY CONTENT image names the formal's profile static through `BoundInvoke.OwnerClrName`; the binder set it to the declaring instance class and the emitter added the factory suffix for `InvokeForm.Factory` only, so SELF and SUPER forms spelled the instance class where the factory class declares the static. The choice is now one member, `OoMethodSymbol.ProfileOwnerClrName` (the factory class for an `IsFactory` method), read by `OoBindResolvedInvoke`, `OoPendingPropertyOp` and the emitter; the emit-side form test and the typed factory-receiver override are deleted. Golden `pb5610_factory_ws_invoke_arg` (SELF, SUPER, class-name and FACTORY OF forms, each printing 05: a bare factory item crosses BY CONTENT, §2002:14.8.22.2 SR10 and SR14 a)) and its 85 refusal.

**PB5686 (landed).** At `--std 2002` the universal INVOKE switch skipped a method found by name whose formal did not match (the 2014/2023 signature match) and raised EC-OO-METHOD; §2002:9.3.5 binds by name and §2002:14.8.22.3 GR7c asks §2002:14.7 conformance (EC-OO-UNIVERSAL). `DialectBehavior.MethodResolutionBySignatureMatch` (changed in 2014, VCR 7.134) gates it: the 2002 arm emits no match, its violation chain is the arity and returning-presence terms plus the new `ArgumentConformance.NameBoundParameterViolation` (the BY REFERENCE conformance relation CALL asks, plus the OPTIONAL and BY VALUE rules), and the typed lane (`OoBinder.ByReferenceArgumentReason`) asks the same relation. An alphanumeric elementary formal opposite a larger group argument (§2002:14.7.1.1 rule 1) crosses through the fixed-image group carrier, which reads the leading positions and writes back over only those. A JUSTIFIED formal takes the same carrier (review finding R1-1: it had been excluded, so `INVOKE U "TNUM" USING G8` into `PIC X(4) JUSTIFIED RIGHT` handed the method all 8 bytes and wrote the 4-byte formal back over the whole group); JUSTIFIED governs only a MOVE into the formal. The repro now prints the five lines the note derived. Golden `pb5686_universal_name_binding` (2002) and its 85 refusal; `pb480_universal_match_relations`, which encoded the 2023 answer at 2002, is re-filed `accept: [2014, 2023]`. Unit `AtCobol2002_TheTypedVerdict_IsTheNameBoundRelation`. Row `2002-GR-14.8.22.3-7` DIVERGES to CONFORMS; `2002-SR-14.8.22.2-10` re-stated without its HOLD.

**PB6071 (retired, not a defect).** A group actual passed BY CONTENT to an elementary formal gives the MOVE's image (§2023:14.9.25.4 GR4: left-justified, space-filled), the same as the CALL twin. Witness `pb6071_group_actual_by_content`.

**PB5580 (left open).** CLASS-ID multiple inheritance is the several-mechanism facility the note's own sizing describes (interface-typed references, linearized binder walks, data and method copy re-emission); none of it was started.

### An EXIT RAISING ACTIVE-CLASS reference at COBOL-2002, and the report condition of a CANCEL's implicit CLOSE

Wave 20262141, group F (kb/Work PB5716, PB5685), carried by wave 20262277 A. Both are a rule written once for the 2023 table, with no edition or no statement in the choice.

**PB5704** (the 2002 names of a function's and a method's conditions) was fixed on this branch too, a second way; main's kb/Work PB6107 had landed the same fix first (`ExceptionNameRule.NameInEdition`), so the finisher carried only the two notes below and retired PB5704 as its duplicate.

**PB5716, EXIT METHOD RAISING an ACTIVE-CLASS reference.** One FACTORY-agreement check served a) and c) of the syntax rule at every edition; COBOL-2002's c) has none (`§2002:14.8.13.2 SR5c`), and `§2002:14.5.12.1.4` item 1 decides at run time that an object that fails the FACTORY condition raises EC-OO-EXCEPTION instead. `EcBinder.RaisingObjectMismatch` now takes the edition and reports the disagreement through an out parameter where `DialectBehavior.ActiveClassRaisingAgreesOnFactory` is false; `EcBindRaising` binds the statement as the named EC-OO-EXCEPTION raise, which the activator receives (`CAUGHT=EC-OO-EXCEPTION`). GOBACK takes the same arm (`§2002:14.8.17.3 GR1, GR3, GR4`). Golden `g2-exit-raising-active-class-factory`; the 2023 refusal stays pinned by `pb5716-goback-raising-active-class-factory`.

**PB5685, the implicit CLOSE of a CANCEL.** It skipped GR5's report-active check (`§2023:14.9.6.4 GR5`), so a CANCEL of a program whose report was active left `ES1` at 31 spaces where `EC-REPORT-NOT-TERMINATED` is due. The note's open question, which checking governs a CLOSE compiled in the cancelled program, is decided in an addendum of the note: the CANCEL statement's, since `§2023:14.9.5.4 GR9` has the CLOSE executed "during execution of a CANCEL statement". The emitted `CloseFiles()` reads the file's reports' active state before the close and notes a close that completed on an active report; `ProgramTable.Cancel` raises the notes once the CANCEL's own effects are complete (a RESUME in a declarative must not leave the program half canceled), through the nonfatal ambient flag `ReportNotTerminatedChecking` that the CANCEL's checking scope sets, so its declaratives run. An INITIAL program's return runs the same block and raises nothing. Goldens `g2can07_cancel_active_report_close` (2002), `pb5685_cancel_implicit_close_active_report_2023` and the 85 refusal.

Rows: `2002-SR-14.8.13.2-5` and `2002-GR-14.8.5.3-9` (DIVERGES to CONFORMS) closed. PB6070 (the record-extent leads of PB5785) was re-probed and left for its own implementer.

### At --std 2002 with EC-BOUND-SUBSCRIPT checking on, SET of an index outside its table raises and leaves the index unchanged

**PB5674.** Re-probed on the branch build before the change: with `>>TURN EC-BOUND-SUBSCRIPT CHECKING ON`, a table of 10 and
`SET IX TO 3`, `TO 11`, `UP BY 20`, `DOWN BY 5`, the run printed `S1=03 S2=11 S3=31 S4=26` and ran no declarative. §2002:14.8.35.3
GR2a.1 (with §2002:8.4.1.2.3 GR2) and GR3b make a value outside 1 through the highest occurrence the EC-BOUND-SUBSCRIPT condition,
the SET unsuccessful and the index unchanged.

**The fix is 2002 alone.** The 2014 text (§2014:14.9.35.3 GR2a.1, GR4) words the range as EC-RANGE-INDEX against the
implementor index range and says the index may refer to an occurrence "not a valid occurrence within this table"; 2023 agrees. The
note's `editions` listed 2014; the probe at `--std 2014` stores 11, as that text requires, and the note now says `[2002]`. A register member,
`DialectBehavior.SetIndexOutsideTableStored` (VCR row 7.136, edge 2014), carries the difference (the inline-edition-comparison drift test refused a predicate in `EditionInfo`). The binder now records each index-name
receiver's table maximum (`SetIndexTarget.Highest`, the OCCURS count) and whether Format 1's sender is arithmetic-expression-1
(`BoundSetTo.ValueIsArithmeticExpression`: index-name-2 and identifier-2 are placed unchanged, GR2a.2 and GR2a.3). `SetEmitter`
emits `SetIndexTableRange.WithinTable` per receiver for Format 1 and `SetIndexTableRange.AugmentWithinTable` for Format 2 where the predicate holds;
PERFORM VARYING and SEARCH keep `CobolIndex.Augment`, as the 2002 text gives them no such rule. With checking not enabled the outcome
is implementor-defined (D-SET-INDEX-UNCHECKED) and the value is still stored; the determination now names the checked arm.

**Goldens.** `set-index-outside-table-checked` (2002; ten legs, two tables), `set-index-outside-table-below-2002` (refused at 85,
COBOL0900), `set-index-outside-table-unchecked` (WiseOwl determination witness). **Rows.** `2002-GR-14.8.35.3-2` and `-3` closed
CONFORMS (GAP 1157 to 1155). Design: `docs/DATA_MODEL_DESIGN.md` D3 now states the 2002 exception.

### PB6436: RecordLayoutNotice leaves the runtime's public surface

**Mechanism.** `WiseOwl.Cobol.Runtime.IO.RecordLayoutNotice` was a public static class of the shipped runtime, with a
public `ResetForTests` whose only caller is `RecordLayoutNoticeTests` and a public `CheckFixedLengthFile` whose only
product caller is `SequentialConnector` (R2 finding runtime-io-3--architecture--f1#6, census R0-0140,
DESIGN-architecture-review §8.7 test-only rule (b)).

**Re-probe.** On main d7fc6cf60f the class and both members were `public` and listed in `PublicAPI.Shipped.txt`
(lines 1592, 3415, 3416).

**Fix.** The type and both members are `internal`. The runtime's `InternalsVisibleTo` already admits
`WiseOwl.Cobol.Tests.Unit`, so no test changed. `PublicAPI.Unshipped.txt` records the three `*REMOVED*` entries.
The predecessor (wave 20262203 C) made the change and was interrupted before its gate; this finisher cherry-picked
it onto main together with the PB5674 branch it continues, and built and tested it.

**Not done.** The note's longer-term Target, which routes the notice through the run unit's diagnostic output and
holds the once-per-path latch on the run unit, changes observable stderr when one process hosts two run units. That
is PB2756's open question and stays a fix-lane lead. A behavior change is never part of a move-and-rename wave (PB2119).

**Neutrality.** The emitted C# cannot change, because no compiler code was touched. The `compare_oracle.py` run
against the merge commit is quoted in the wave report. The build reports 0 warnings and 0 errors.

**Tests.** `dotnet test` filtered to RecordLayoutNotice, FixedFileAttributeFormat, RunUnitStateDrift,
ProcessGlobalCollectionDrift, ProcessStateOwnerDrift and ReportFileRegistrationEmitter: Passed 73/73. The PB5674
goldens on the merged tree: Passed 3/3.

**Self-review.** Architecture: one owner of the notice, now internal. Code: every caller is in the runtime or the
unit tests. Performance: no change. Duplication: none.

### The FLAG ON/OFF fold and the flag warning are each written once

kb/Work PB2737 (an R2 duplication finding of the PB1754 architecture review). Whether a migration-flagging option is ON at a
site, and the warning a flagged construct then draws, were each written twice. The conditional-compilation stage kept its own
`FlagScanState`, a dictionary of the options with its own ALL fan-out and PUSH/POP carrier, and its own `DirectiveDiag.FlagWarn`.
The compiler's `FlagState.IsOnAt` and `FlagConformancePass.Flag` held the other copies. The stage's copy of the warning had
already drifted: it built no construct id and no citation.

Re-probe on this tree: a FLAG-14 ALL ON program with a DEFINE `1 + 2`, an `>>EVALUATE` with WHEN and WHEN OTHER, and a
PUSH FLAG-14 / FLAG-14 OFF / POP FLAG-14 bracket warned at lines 2, 3 and 13 and not inside the bracket. The output is the
same after the change.

Fix shape:
- `FlagState` moved from `WiseOwl.Cobol.Compiler/Binding` to `WiseOwl.Cobol.Frontend/Preprocessor`, beside `FlagEvent`. It
  owns the one fold. The last toggle in effect before the site that `FlagEvent.Affects` the option decides. A toggle affects
  an option of its own directive when it names the option or selects ALL. With no such toggle the option is OFF
  (§2023:7.3.15.4 GR5). The fold is `DirectiveTimeline.TryLastInEffectBefore`.
- `FlagState.Scan` is the stage's running form. It keeps the toggles read so far in encounter order and asks the same fold.
  Its per-directive PUSH/POP carrier saves a count and drops the later toggles on restore (§2023:7.3.22.4 GR1,
  §2023:7.3.20.4 GR1).
- `FlagOptions.Warning(option, where)` builds the warning (code, construct id, message, citation). `FlagConformancePass.Flag`
  reports it through its sink. The stage reports it through `BagSink` (`DirectiveDiag.FlagWarning`). `FlagScanState`,
  `DirectiveDiag.FlagWarn` and the public `FlagDirectiveLine.WarningCode` and `ConstructId` are deleted.
- `tests/WiseOwl.Cobol.Tests.Unit/FlagFoldDriftTests.cs` pins it. Only the four producer, carrier and fold files name
  `FlagEvent`, and only `FlagOptions.Warning` reads the four flag-warning descriptors. The test also checks the running
  fold (the default, the fan-out, the last toggle, a POP of one directive leaving the other alone) and the warning's shape.

Behaviour-neutral: `=== ARCH-ORACLE: IDENTICAL — 23502 cases (baseline 00712111ce27, new c89c10f15c09-dirty) ===`. Both sinks
render code, message and flag only, so the construct id and citation the stage's warning now carries do not show.
Inventory: `record_verdicts` re-pointed the rows that named the moved and deleted members. 2023: 8 rows, 10 witnesses
re-sited, GAP 1 → 1. 2002: 1 row, GAP 1148 → 1148. Design: `DESIGN-flag-directives.md` D3/D4 and `DESIGN-cc-in-copy.md`.

The branch also carries wave 20262150 group H's PB5674 (SET index outside the table at 2002), merged unchanged.

### Wave 20262277 A: four stranded branches carried onto main in one branch, one train red fixed at its root

Wave 20262277 group A was a finisher. Five predecessor branches had returned SPLIT with finished work that never landed. Four of them are carried here:
worktree-wf_af497aee-26c-3 (PB5610, PB5686, PB6071), worktree-wf_af497aee-26c-8 (PB5716, PB5685, PB5704),
worktree-wf_2fd6cbd8-660-2 (PB5674, PB6436) and worktree-wf_bd30c11f-c3a-1 (PB2737, its two own commits only). The fifth,
worktree-wf_05bb8d55-c0a-5 (PB2316), is not carried (below). The branch also merges train-20261203T001030Z (PB6706, PB2622,
PB6685), as the dispatch asked. Each predecessor's entry stays beside this one; this entry says what the carrying changed.

**Main had moved under every branch.** `ActivationRelations` is now `ActivationMatch`, `ArgumentConformance`, `ActivationSignature`
and `ReturningConformance` (kb/Work PB6606), so PB5686's `NameBoundParameterViolation` went into `ArgumentConformance` beside
`CallArgumentViolation`, the relation it delegates to. Its typed-lane signature took main's `setRules` parameter as well as the
dialect level. Main had used DialectBehavior 61 to 77 and VCR rows 7.117 to 7.133, so the carried behaviours were renumbered:
`MethodResolutionBySignatureMatch` 78 (VCR 7.134), `ActiveClassRaisingAgreesOnFactory` 79 (7.135) and `SetIndexOutsideTableStored`
80 (7.136). The facts file and the 2002 lineage screen were regenerated from the tree. The runtime major went to 39 through
`abi_pin.py bump --runtime-major`, because PB6436 removes public members. The citation baseline was rewritten for the moved lines (1842 entries, none added).

**PB5704 was not carried; it is retired as a duplicate.** Main's kb/Work PB6107 had landed the same defect first through
`ExceptionNameRule.NameInEdition`. Re-probed on this build at `--std 2002`, the note's two repros print `CAUGHT=EC-PROGRAM-NOT-FOUND`,
`W=[INIT]` and `F-CAUGHT 01=EC-PROGRAM-ARG-OMITTED`, `W=[----]`, the expected lines. Carrying the branch's second mechanism
(`DialectBehavior.ActivationExceptionsSplitByElementKind`) would have left two answers to one question. So the squashed diff of
26c-8 was applied without PB5704's half, and PB5716's and PB5685's shared-file hunks (EcBinder, ProgramTable, ProgramRegistry)
were ported onto main's code by hand. Main had also split `w59h_non_cobol_names_not_found` under PB5703, so the branch's 2023
copy of that golden was dropped.

**The train red PB5674 drew is fixed at its root.** Train 20261130T161940Z went RED on `ValuesLayerRaiseDriftTests` (CobolIndex
9 ambient reads, measured 5). PB5674's 2002 table-range raise read `ExceptionState` from inside the values layer, which kb/Work
PB6247 forbids. The raise is the SET statement's raise-and-decide, so it moved to `Runtime/Verbs/SetIndexTableRange`
(`WithinTable`, `AugmentWithinTable`), above the values layer. The emitter calls it through `RuntimeApi.IndexWithinTable` and
`IndexAugmentWithinTable`. Its two 2002 rows were re-sited by batch, and `CobolIndex` is back at its measured 5.

**PB2316 was carried, then reverted.** The CobolReport extract built and passed Unit and RepoDrift. Then the gate audit CODE READ
LANDING went RED: the move touches 71 stored 1985 code reads (9 pure re-sites and 62 owed a reader and a refuter, kb/Work PB6614).
So it was reverted to keep the eight behaviour notes landable. `kb/Work/PB2316/2026-12-02-owed-1985-code-reads.md` gives its
finisher the four steps, and `worktree-wf_05bb8d55-c0a-5` still carries the work.

**Not done:** PB5580 (CLASS-ID multiple inheritance). Its own design addendum sizes it as several mechanisms, each needing a full gate,
so it is left open for its own campaign starting at slice (a). It is not held on this branch.

Targeted verdicts after the revert: Unit `Passed! - Failed: 0, Passed: 44092`; RepoDrift `Passed! - Failed: 0, Passed: 273`;
Conformance, filtered to the group's goldens, the re-filed OO goldens and the Report Writer, SET, CANCEL, EXIT, GOBACK and FLAG
clauses: `Passed! - Failed: 0, Passed: 2129`.

