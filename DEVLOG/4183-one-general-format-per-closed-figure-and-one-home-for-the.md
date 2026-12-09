## Entry 4183 — 2026-11-30 09:16 PST — One general format per closed figure, and one home for the parse layer's grammar facts (PB6452, PB6454, PB6458); PB6473: every file clause's data-name operand resolves through the one ResolveClauseOperand

### One general format per closed figure, and one home for the parse layer's grammar facts (PB6452, PB6454, PB6458)

Wave 20262205 group A: three R2 unify findings of the PB1754 review, two mechanisms.

**PB6452: the closed formats' three tables named one format three ways.** `ClauseCardinalities.ByClauseContext`,
`ClosedFormats.ByContext` and `ParagraphPeriods.ByContext` each carried their own copy of a closed general format's 2023
subclause, its 1985 locator and its subject. Re-probed on this tree through the §4 oracle's own cases: at `--std 85` a
repeated FD clause (pb917-fd-block-contains-twice) cited "ANSI X3.23-1985's general format", while the unrecognized clause
of the same entry cites §1985:VII.3.2.2, §1985:VIII.3.2.2 and §1985:IX.3.2.2; the identification division was
"identification division" in one table and "IDENTIFICATION DIVISION" in the other. Fix: `Frontend/Cst/GeneralFormat.cs`,
a sealed class with a private constructor and one member per figure (13), carrying the 2023 subclause, the 1985 subclauses
(one per I-O module where each prints its own), subject, noun and format label, and the one citation `CitationIn(edition)`.
`ClauseList` became `(Format, Figure, Earlier)` with the per-edition counts and order in `ClauseFigure`, so an earlier
figure cannot name another format; `ClosedFormat` is `(Format, Diagnostic)`; `ParagraphPeriod` is `(Format, Printed,
OwnSentence, Printed1985)`. `ClosedFormatPass` reads the noun from the format instead of reaching into `ClosedFormats`.
`GeneralFormatDriftTests` holds every row to `GeneralFormat.All`, every key two tables share to one format, each format to
its shape and its citation per edition. Oracle (`compare_oracle.py --diff`, base a14a9e360221): `=== ARCH-ORACLE:
DIFFERENT — 17 of 23858 cases differ`, every one this note's target: a COBOL2423/2987/3407/3408 message at 85 now cites
the format's own 1985 subclause (§1985:VI.3.2.1, §1985:VI.4.4.2, §1985:VI.4.5.2, the FD's and file control entry's module
subclauses, all four I-O-CONTROL modules), and the identification division's subject is IDENTIFICATION DIVISION at every
edition (the pb6009 golden follows). Codes, severities and positions are unchanged.

**PB6454 and PB6458: the parse layer's grammar facts.** Eighteen statics of `CobolErrorStrategy` and `AdmittedKinds`
held facts read from the ATN in four memo idioms (ConcurrentDictionary, Lazy, `??=` under a benign race, an sbyte[]),
some from a recognizer argument, walked by ten hand-written closures with their own edge rules and three ways of listing
a rule's states. Fix: `Frontend/Parsing/ParserGrammarFacts.cs` holds every one, over `CobolParserCore._ATN` alone, memoized
as a `Lazy<T>` (whole-grammar facts) or a `PerIndex<T>` (an array per rule or state, value before flag, so the
every-Sync `ReachesErrorProduction` stays an array read). FIRST sets read the ATN's own memo (`FirstOf`), so three caches
went. `StatesOf(rule)` is the one listing; `Closure(state, ClosureEdges)` is the one epsilon closure, its flags (`Calls`,
`Predicates`, `RuleEnds`) carrying exactly the five walks' rules; `RulesReachedFrom` the rule-level walks. Sibling sweep
(grep of `CobolParserCore._ATN`, `atn.states` scans and static token-set caches over `src/WiseOwl.Cobol.Frontend`):
`CobolParserCoreBase.StatementOpeners` (a second copy of the statement starts) and `FollowSet` (a full ATN scan per rule,
now the `CallsTo` index), `ClosedFormats.EntryNameOnlyWords`, `LiteralTokens.Whole` (now `WholeLiterals`), the
`ReservationGateRewriter.RuleSpells` scan (now `StatesOf`) and `TokenRetypes.IntrinsicKeywordNameTokens` moved too.
`ParserGrammarFactsDriftTests` refuses the three shapes anywhere else in the front end. Oracles: the diagnostics oracle
shows PB6452's 17 cases and nothing else; `=== PARSE-ORACLE: IDENTICAL — 23858 cases`.

**Self-review.** Architecture: one type per job (the format, the facts), the tables keep only their deltas. Full code:
each closure's edge rules re-derived from its old body before it was replaced (the FirstTokenEdges and HeaderWords walks
expand a rule's stop state, the call-entering walks do not; kept, and named by `RuleEnds`). Performance: the Sync-path
memo stays an array; `ReachesABlock` no longer scans every ATN state per rule. Duplication: the statement openers had two
copies, now one. A latent oddity is kept, not changed (behavior-neutral wave): `FirstTokenEdges` leaves a nullable rule
through its stop state into every caller's follow, reported as a lead.

**Tests.** Unit (whole project) and the conformance refusals; see the group's report for the verdict lines.

**Replay (wave 20262219).** Train 20261130T002329Z's gate was RED on its audits: `drift_rules.py --check` named `ParserGrammarFactsDriftTests` a tree-wide sweep without `[Trait("Sweep", "tree")]`; the trait is added. The two commits were cherry-picked onto main d7fc6cf60f; main's PB6207 had meanwhile added a hand-rolled `RelationalOperators` cache to `AdmittedKinds` (the sibling the drift test now refuses), which became `ParserGrammarFacts.RelationalOperators`, FIRST of `comparisonOperator` read through `FirstOf` (the ATN memoizes it). `TwoArmCiteRatchetDriftTests`'s baseline drops 669 to 667. Verdicts: Unit `Passed!  - Failed: 0, Passed: 43619`; RepoDrift 269 passed plus the ratchet after its baseline; Conformance `Passed!  - Failed: 0, Passed: 29753`.

### PB6473: every file clause's data-name operand resolves through the one ResolveClauseOperand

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

