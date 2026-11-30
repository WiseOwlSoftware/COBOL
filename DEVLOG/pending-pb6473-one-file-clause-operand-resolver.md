## PB6473: every file clause's data-name operand resolves through the one ResolveClauseOperand

Wave 20262218, group C: the FILE-CONTROL binder (cluster PB1754, R2 data-binding-4). One mechanism landed, PB6473. PB6470
step 1 was built but held back; see the end.

**The mechanism.** `DataBinder.ResolveClauseOperand` was documented as the one resolver of a file clause's data-name operand.
Two copies of its sequence remained: the record keys' local `ResolveKeyOperand` inside `FileControlBinder.ResolveFiles`, and
the body of `FileControlBinder.ResolveAssignUsing`. Each repeated the candidate set, the capture-refusal ask, the
report-item refusal and the ambiguity verdict by hand.

The ASSIGN USING copy had lost the capture-refusal ask. The re-probe on this build confirmed the cost.
`SELECT F1 ASSIGN USING WS-NAME (1:4)` at `--std 2023` printed two errors:
- COBOL2024: data-name-n is reference-modified (§2023:8.4.3.3.3 NOTE).
- COBOL1810: "shall reference an alphanumeric data item and no such data item is described" (§2023:12.4.5.2 SR7).

That is two verdicts about one fault, which kb/Work PB6041 forbids.

**The fix.**
- `ResolveClauseOperand` gains `out bool refused` and `clauseRuleReportsAbsence`.
- The key's SR2 row (§2023:12.4.5.12.3 SR2) and ASSIGN USING's SR7 word a name that nothing describes in their own rule's
  words, so they pass the flag. Every other caller passes `out bool _`.
- Both copies are deleted.

The note proposed an in-record-of-file preference. It was not carried over, because the key copy's in-file guard was a
dead conjunct. `ReportEntryReferenceRefused` returns false at two or more survivors. "A candidate lies in the file's
records and the count is not 1" means two or more, and two or more is §2023:8.4.2.2.3 SR1's ambiguity either way.

After the fix:
- the refmod probe prints COBOL2024 alone;
- `ASSIGN USING NO-SUCH` still prints SR7's COBOL1810.

**Tests.**
- `RefusedFileClauseOperandTests.AssignUsing_RefusedOperand_IsTheOneRefusal` checks that the program draws exactly one
  diagnostic. A refmod operand gives COBOL2024 at 2002, 2014 and 2023. An ambiguous name gives COBOL1639 at 2002 and 2023.
  ASSIGN USING is new in COBOL-2002.
- `ClauseOperandCaptureDriftTests.FileResolve_AsksTheOneClauseOperandResolver` checks that the resolver's body holds its four
  steps, and that `FileControlBinder.Resolve.cs` asks none of them and calls the resolver.
- `ReportItemReferenceTests.EveryUndefinedNameArm_AsksTheOneRefusal` names the two arms by their call to the one resolver.
- `docs/REPORT_WRITER_DESIGN.md` lists the arms the same way.

No inventory row changed.

**Sibling sweep.** These arms already used the resolver: FILE STATUS, RELATIVE KEY, LINAGE, PADDING CHARACTER, RECORD
DEPENDING ON, VALUE OF, APPLY COMMIT and the report OCCURS DEPENDING ON. These are other questions, not copies:
- `ReportSectionBinder.LookupQualified`: a report section clause may name a report item, and no operand there is refused at
  capture.
- The key-level COLLATING SEQUENCE operand: one candidate set of two readings.
- The APPLY COMMIT enclosing-element screen.

**Self-review.**
- Architecture: one resolver.
- Code: the cited rules are as before.
- Performance: no new allocation.
- Duplication: two copies deleted.

**PB6470 step 1 is held.** The extract of `IoControlBinder` was built and proven:
- `=== ARCH-ORACLE: IDENTICAL — 23899 cases ===`
- witness loss GREEN
- RepoDrift 270/270

It moves `FileControlBinder.IoControl.cs`, so the gate's CODE READ LANDING audit is RED: 27 stored 1985 code reads cite that
path and each is owed a re-read. The step is kept on the local branch `pb6470-step1-iocontrolbinder-w20262218c` (6124f275e9),
so that red does not hold PB6473 back. `kb/Work/PB6470/2026-11-30-step-1-held-on-code-reads.md` records what it needs.

**Verdicts.**
- Conformance `RefusedFileClauseOperandTests`: Passed 50/50.
- Unit filter (ClauseOperandCapture, ReportItemReference, DataNameResolution, ClauseOperandQualification,
  BinderMemberReaders): Passed 47/47.
- The oracle was run over this change together with step 1: `=== ARCH-ORACLE: IDENTICAL — 23899 cases (baseline
  c0edc06529f7, new f0f23ce2ae1d-dirty) ===`.

**The train red, and its replay (wave 20262219 D).** Train 20261130T141841Z went RED on one Unit case,
`NameTableOwnershipDriftTests.EveryStringTakingMember_ThatGivesASymbol_IsClassified`: rule (3)'s classification file
`tests/WiseOwl.Cobol.Tests.Unit/Listing/string-parameter-members.json` still named `ResolveClauseOperand`'s old signature
`(WrittenDataName, string, DiagnosticCursor, bool)`, so the new one `(…, out bool, bool, bool)` was an unclassified site and the
old entry was STALE. The member's strings still only word a diagnostic, so the entry's reason stands; its signature now names the
new parameters. The two commits were replayed by cherry-pick onto main d7fc6cf60f. Verdicts on the replay: the drift test
`outcome="Passed"`; the Unit filter above plus NameTableOwnershipDrift, ConfigurationBindersBoundary, ReferenceIdentification and
DataBinderNameReference: Passed 69/69; Conformance `RefusedFileClauseOperand`: Passed 50/50.
