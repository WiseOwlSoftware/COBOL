# DESIGN: what happens when a statement is interrupted

Scope: the execution of one procedure division statement that meets an exception condition: which operands have been
identified and in what order, which effects have happened, which phrases run, what status is visible, and where control
goes after a conditional phrase, a WHEN phrase, a USE procedure, RESUME, propagation or termination. This document
states the rules of the standard, what the compiler does today, the structure to build, and the steps that reach it. It
is a design; nothing in it is implemented.

## 1. Recommendation

Do not build one model of statement execution from which the code of every statement is derived. Build three smaller
things, in this order:

1. **One disposition function.** "A condition was raised here, a handler answered this: what now" is one total function
   in the run time, over five inputs: the condition's own rule, the statement's own rule, the phase of the statement
   (identifying its operands, or operating), the handler's answer, and the edition. `NonfatalOutcome` is that function; the types of its inputs are still to
   change (section 7.2).
2. **An interruption matrix as a test**: statement form x interruption point x handler x edition x back end, generated,
   with the expected trace computed from a declared step list for each form. It is
   `tests/WiseOwl.Cobol.Tests.Conformance/Interruption/` (section 4.1). Section 4 describes the hand-checked sweep it grew from.
3. **An interruption profile on every bound statement**, a required member of the closed `BoundStatement` hierarchy: its
   phrases, its own completion rule, and its ordered steps (identify an operand, store into a receiver, perform the
   operation, set a status). A statement kind that states none does not build. The compiler derives from it the parts
   that are the same for every statement: the guard, the landing, the NOT-phrase gate, the identification phase and its
   order, and the status that must be set before a handler runs. The stores and the operation of each statement stay
   hand-written code in its verb emitter.

The steps of the profile are a description that the matrix checks. They become the source of the generated
identification code family by family, and only for a family in which the matrix or a new defect shows the hand-written
order to be wrong (section 9 marks the two places to stop).

The smallest part worth doing alone is steps 1 and 2 of section 9.

The strongest argument against the design is in section 10.3: after the nonfatal rule was made one function, the sweep of
section 4 found the disposition right in every cell it ran, and nine of the seventeen defects examined are not touched by
any part of this design.

## 2. The rules

Each edition is cited from its own text. A cell without a citation for an edition was not checked for that edition.
"Left" means control goes to the implicit CONTINUE after the statement and the statement does nothing more. "Finishes"
means the statement goes on from the point of the interruption as if the condition had not been raised.

### 2.1 Order of evaluation

| Rule | 2002 | 2014 | 2023 |
|---|---|---|---|
| The steps of identifying one identifier, in order: locale, function, inline invocation, subscript, property, length, reference modification; a step that needs another identifier or an expression evaluates it in full first | §2002:14.5.4 | §2014:14.6.4 | §2023:14.6.4 |
| Default: "the identifiers within a statement are evaluated in left to right order as the first operation of the execution of that statement" | §2002:14.5.4 | §2014:14.6.4 | §2023:14.6.4 |
| A subscript out of range sets EC-BOUND-SUBSCRIPT (fatal) | not checked | not checked | §2023:8.4.2.3.4 GR2 |
| MOVE: the sender is identified once, before the first move; each receiver "immediately before the data is moved to the respective data item" | not checked | not checked | §2023:14.9.25.4 GR1 |
| Arithmetic: the identifiers of the initial evaluation at the start; each receiver "as each data item is accessed"; a size error in the initial evaluation changes no receiver; a size error in one store leaves that receiver and "processing proceeds to the next resulting data item to the right" | §2002:14.6.6 | §2014:14.7.6 | §2023:14.7.7 |
| INSPECT: every identifier once, first | not checked | not checked | §2023:14.9.22.4 GR6 |
| INITIALIZE: "as if a separate INITIALIZE statement had been written for each identifier-1 in the same order" | not checked | not checked | §2023:14.9.20.4 GR3 |
| PERFORM VARYING and UNTIL: an induction variable each time it is set or augmented, a FROM or BY operand each time it is used, the operands of a condition "each time the condition is tested" | not checked | not checked | §2023:14.9.28.4 GR12 |
| SEARCH: "Any subscripting specified in a WHEN phrase is evaluated each time the conditions in that WHEN phrase are evaluated"; the item of the VARYING phrase by the default | not checked | not checked | §2023:14.9.37.4 GR1 |
| ACCEPT, CANCEL, RECEIVE, UNSTRING, STRING, DISPLAY, CALL, EVALUATE, IF, SET: no rule of their own was found in the 2023 text (ACCEPT, CANCEL, RECEIVE, UNSTRING and STRING searched; the others assumed from the probes agreeing with the default) | — | — | default |
| Which condition selects, when several occur: "the first one that occurs in the order of evaluation of the statement" for a format 3 USE; otherwise "the one that is set to exist is undefined" | not checked | not checked | §2023:14.9.49.4 GR11, §2023:14.6.13.1.1 |

### 2.2 A nonfatal condition

| Case | 2002 | 2014 | 2023 |
|---|---|---|---|
| Checking not enabled | goes on as the statement's rule says, else as if no condition (§2002:14.5.12.1.3) | the same (§2014:14.6.12.1.3) | "execution continues as if the exception did not occur" unless a specific rule (§2023:14.6.13.1.4) |
| Enabled, the statement has a conditional phrase without NOT | the phrase runs, as the statement's rules say; nothing else (item 1) | the same (item 1) | the same (item 1) |
| Enabled, a WHEN phrase of a containing PERFORM names it | no such phrase | no such phrase | the WHEN statement runs, no USE procedure runs, a NOT phrase is not executed (§2023:14.6.13.1.4 item 2); then the statement is left (§2023:14.9.28.4 GR20) |
| Enabled, a USE procedure applies and completes normally | the statement **finishes**: "execution continues as specified in the statement for normal execution"; its NOT phrase is not executed (§2002:14.5.12.1.3 item 2) | the same (§2014:14.6.12.1.3 item 2) | the statement is **left**: "control is returned to an implicit CONTINUE statement following the statement whose execution caused the exception" (§2023:14.9.49.4 GR13a); its NOT phrase is not executed (§2023:14.6.13.1.4 item 3) |
| The same, the USE statement names an EC-I-O name | after the procedure, control goes to "the next executable statement following the input-output statement" (§2002:14.8.45.3 GR12) | the same (§2014:14.9.45.3 GR12) | the same (§2023:14.9.49.4 GR12) |
| Enabled, no phrase and no procedure | "Execution of the statement continues as specified in the rules for that statement" (item 3) | the same (item 3) | the same (item 4) |
| An exception object from EXIT or GOBACK, a USE procedure of the activating element completes normally | not checked | "execution continues as specified in the activating statement for normal execution" (§2014:14.6.12.1.4) | the same words: the activating statement finishes (§2023:14.6.13.1.5) |
| Any condition while an arithmetic statement with a SIZE ERROR phrase identifies its operands | it is processed as its own rule says "and execution of the arithmetic statement ceases" (§2002:14.6.4) | the same (§2014:14.7.4) | the same (§2023:14.7.5) |
| Any condition while the arguments of a CALL or INVOKE are evaluated, handled or not | "no program is called" (§2002:14.8.4.3 GR3a); "no method is invoked" (§2002:14.8.22.3 GR7a) | the same (§2014:14.9.4.3 GR3a, §2014:14.9.22.3 GR7a) | the same (§2023:14.9.4.4 GR3a, §2023:14.9.23.4 GR7a) |
| Any condition while the arguments of a function or of an inline method invocation are evaluated, handled or not | "no function is activated" (§2002:8.4.2.2.3 GR5a), so the reference has no value and the statement is **left** (D-FUNCTION-NOT-ACTIVATED) | the same (§2014:8.4.2.2.3 GR6a) | the same (§2023:8.4.3.2.4 GR6a) |
| The same in a clause of a report, during a GENERATE or TERMINATE | the statement goes on with "the next report item, line, or report group" (§2002:14.8.15.3 GR8, §2002:14.8.42.3 GR5): the item, the conditional entry or the addend without a value is left out | the same (§2014:14.9.15.3 GR8, §2014:14.9.42.3 GR5) | the same (§2023:14.9.16.4 GR8, §2023:14.9.46.4 GR5) |
| The condition's or the statement's own rule says what follows (EC-BOUND-OVERFLOW after RESUME AT NEXT STATEMENT, EC-BOUND-SET, SET SIZE, an empty THROUGH range, GENERATE, TERMINATE, VALIDATE) | — | not checked | that rule wins: §2023:8.5.1.9.6 GR1 checked; the others are listed in determination D-NONFATAL-PROCEDURE-COMPLETION and were not re-read here |

### 2.3 A fatal condition (2023; §2023:14.6.13.1.3, items in order)

1. A conditional phrase without NOT that the statement's rules give the condition to: the nonfatal procedure applies.
   For a size error with a SIZE ERROR phrase "no statements in an applicable WHEN phrase in a containing PERFORM statement
   are executed and no EC-SIZE exception declaratives are performed" (§2023:14.7.5).
2. A MERGE or SORT statement: its own rules.
3. A fatal EC-I-O condition: 9.1.13 first, then the items below unless the implementor says otherwise.
4. A WHEN phrase: it runs, then the run unit is terminated abnormally. Only RESUME goes on (NOTE 1).
5. A USE procedure: it runs; "If execution of the declarative completes normally the execution of the run unit is
   terminated abnormally."
6. PROPAGATE ON: as if GOBACK RAISING LAST EXCEPTION.
7. Enabled and none of the above: abnormal termination.
8. Not enabled: implementor-defined.

§2014:14.6.12.1.2 and §2002:14.5.12.1.2 have items 1, 5, 6, 7 and 8 of this list and no WHEN, SORT or EC-I-O item.

### 2.4 RESUME, statuses and the end of the handler

| Rule | Citation |
|---|---|
| RESUME AT NEXT STATEMENT goes to the implicit CONTINUE that "immediately follows the end of the statement that was executing"; for a propagated condition the CALL or INVOKE, or the statement holding the function or inline invocation; the lowest-level statement, not its container | §2023:14.9.33.4 GR2 (§2014:14.9.31.3 GR2 read, the same) |
| RESUME inside a GLOBAL declarative "is the equivalent of the execution of a CONTINUE statement" | §2023:14.9.33.4 GR1 |
| A declarative does not complete normally if it executes EXIT PROGRAM, GOBACK, RESUME or STOP, "or a fatal exception occurs within the scope of the declarative" (the last clause is 2023's alone) | §2023:14.6.13.1.2 |
| The I-O status is set "prior to the execution of any imperative statement associated with that input-output statement or prior to the execution of any applicable exception processing statements" | §2023:9.1.13.1 |
| A fatal I-O status after which the implementor continues: control goes to the end of the statement and "Any NOT AT END or NOT INVALID KEY phrase specified for that statement is ignored" | §2023:9.1.13.1 |
| AT END or INVALID KEY on the statement: no other exception processing runs for that condition. DELETE FILE with ON EXCEPTION: only that phrase | §2023:9.1.13.1 |
| "All exception status indicators are cleared at the beginning of the execution of any statement" | §2023:14.6.13.1.1 |
| An activation that fails before its first statement: resources are released, then the exception procedure runs | §2023:14.6.13.3 |

### 2.5 The two positions already taken

**"At 2023 a statement is left after its nonfatal USE procedure completes normally; 2002 and 2014 finish it."** It
holds, with three limits that the code must keep and that the tests should name:

- The 2023 text has two sentences. §2023:14.6.13.1.4 item 3 says "execution continues as specified in the rules for
  normal execution"; §2023:14.9.49.4 GR13a says where. Reading GR13a as the rule item 3 refers to is a reading, not the
  only one; §2023:14.9.28.4 GR20 says the same of a WHEN phrase in plain words, and the two handlers should not differ.
  The 2014 and 2002 USE statements have no rule 13 (format 3 ends at GR12), so "finishes" is the only text they have.
- A USE procedure for an EC-I-O name leaves the input-output statement at every edition (GR12 of each).
- An exception object finishes the activating statement at every edition, 2023 included (§2023:14.6.13.1.5).

**"After a handled condition NOT ON EXCEPTION is not executed."** It holds at 2002, 2014 and 2023 for a USE procedure,
and at 2023 for a WHEN phrase as well (§2023:14.6.13.1.4 item 2: "is also not executed"). At 2023 it has work to do only
where the statement goes on (section 2.2, last row) and for a warning status of a successful input-output statement.

## 3. What exists, measured

Tree `f19edbb7ab`. Counts are from `grep` over `src`, `obj` excluded; where a pattern could miss a spelling the number
is a lower bound and says so.

### 3.1 Who decides which question

| Question | Where it is decided | Shared or per statement |
|---|---|---|
| Is a guard emitted at all | `EcNameSetBinder.EcWrap` wraps the statement in `BoundEcChecked` when a condition is enabled at it; `EcCheckingEmitter.EmitChecked`, `EmitGatesOrInner`, `EmitGatesWithin`, `EmitArgOrPlain` (`Lowering/EcCheckingEmitter.cs`) emit the gates and catches | shared; one creation site, every statement |
| A fatal condition the run time detects | `ExceptionEngine.FatalIfEnabled` (48 callers in `Runtime/Exceptions/ExceptionState.cs`) throws `CobolFatalException`; the guard's catch selects and applies the default | shared |
| A nonfatal condition the run time detects | `ExceptionEngine.NonfatalIfEnabled` (10 callers) selects in place and returns, or throws `RaiseResumeSignal` | shared |
| A condition an emitted site raises (a propagated condition, CALL, SEARCH, CONTINUE, messaging) | `ConditionRaiseEmitter.Select` (5 call sites found in `Lowering/Verbs`, lower bound) | shared function, per-statement call |
| Where control goes after a nonfatal procedure | `ExceptionEngine.NonfatalOutcome`, with three inputs that arrive by three routes: the enum `AfterProcedure` (4 members, a column of the catalog, `EcInfo.After`), the run-time flag `NonfatalGoesOnChecking`, set by the guard when `EcStatementInfo.StatementName` is `"GENERATE"`, `"TERMINATE"` or `"VALIDATE"` (`EcCheckingEmitter.GoesOnAfterNonfatal`), and `DialectBehavior.NonfatalProcedureLeavesTheStatement` | one function; the statement's part is a list of names |
| The same for a successful input-output statement with a warning | `ExceptionEngine.HandledWarning`, from the generated `__IoCheckEc` (42 references in 9 lowering files) | a second path |
| The same during the identification of an arithmetic statement | `ExceptionEngine.NonfatalOutcome`, by the flag `IdentificationEndsStatement`; `ObjectOutcomeOf` for an exception object; `OperandIdentificationPhase`; `ArgumentOutcomeOf` and `ArgumentObjectOutcomeOf` for a step of an argument of a function or an inline method invocation (`BoundStatement.ArgumentEvaluation`), known where the pickup is emitted; the count `ArgumentDepth` for EC-DATA-CONVERSION of a content an argument reads, kept by `ArgumentConditions` | the same function; the flag and the count are a fourth and a fifth route to it |
| What goes on without the value | every raise site answers `DispatchResult.NoValue`; a statement's landing falls through to the next statement, and `ReportSectionEmitter.WithoutValue` leaves the placement, the PRESENT WHEN condition, the SUM addend or the CODE evaluation | one answer, decided where the value is asked for |
| The NOT phrase after a handled condition | `ActivationContext.HandledNonfatals`, compared by `EcCheckingEmitter.NothingHandled`; asked through `ConditionalPhrase` (13 uses in 9 files) | shared helper, called by each verb emitter that has a NOT phrase |
| The SIZE ERROR phrase | `SizeErrorScope` (331 lines; 8 uses in 6 files) | the arithmetic family |
| The I-O status before a handler | `EcCheckingEmitter.WithStatusStores`, `PendingStatusStores` (5 uses), `IoStatements.IoOperation` | shared for the statement kinds that function lists |
| When an operand is identified | the binder stages evaluations ahead of the statement (`Hoist` 18 calls, `Stage` 7, `HoistCell` 6, in 19 files of `Compiler/Binding`), `StatementBinder.ImplicitStatement` (6 uses) splits a statement into one per operand, `BoundSequence` (7 creation sites), `BoundHoldValue`, `BoundIdentify`; lowering then decides again with `PlaceIdentification.SenderFirst` (about 25 call sites), `InCaptureFrame` (6) and `Declare` (5); the range check of a subscript is in the place access each verb emitter writes | **per statement, in three layers** |
| Edition differences | about 94 `DialectBehavior` members; 3 are read in `Runtime/Exceptions`, 37 uses in 20 lowering files (not all about interruption) | flags |

The statement layer is 110 `Visit` methods in `StatementEmitter` over a closed `BoundStatement` hierarchy, 61 files in
`Lowering/Verbs`, 73 in `Compiler/Binding/Procedure/Verbs`.

### 3.2 What forces agreement today

- The disposition after a nonfatal procedure is forced by construction for every raise that goes through
  `NonfatalIfEnabled` or `ConditionRaiseEmitter.Select`: both call `NonfatalOutcome`.
- The fatal default is forced by construction: `Select` is the one place it is written.
- Fatality and the checking bit of each run-time raise are the condition's catalog row (`CheckedConditionTests`).
- The NOT-phrase gate is forced by nothing but the conformance case that executes nine statements twice. A statement
  with a NOT phrase whose emitter does not go through `ConditionalPhrase` is not caught.
- The order of identification is forced by nothing. The binder's staging, the lowering's `SenderFirst` and the place
  access agree where someone made them agree for that statement.
- "Goes on after a nonfatal procedure" for a statement is a string comparison on the statement's name.

### 3.3 Cost to an ordinary program today

A statement at which nothing is enabled gets no `BoundEcChecked`, no gate, no catch and no handled-count local. The
design keeps that: everything in section 7 is compile-time data, and the only emitted text it changes is inside a guard
that already exists.

## 4. The sweep

Programs, outputs and the full list are in `E:/COBOL-coord/scratch/fable-design/interruption/` (`NOTES.md`, `probes/`).
A tracing function in each operand position displays its argument and, at a chosen position, raises a nonfatal user
condition or returns a subscript out of range. Each of 28 statement forms was run with the interruption at each
position, with a USE procedure that completes normally, one that executes RESUME AT NEXT STATEMENT, a fatal condition
with RESUME, and (2023) a WHEN phrase in place of the USE procedure; at `--std 2002`, `2014` and `2023`. The 2023
program was also run on the cecil and srm back ends: the output is byte-identical.

Forms: MOVE (two shapes), COMPUTE and SUBTRACT with and without SIZE ERROR, ADD, ADD GIVING, MULTIPLY, DIVIDE
REMAINDER, ADD CORRESPONDING, STRING (two), UNSTRING (two), INSPECT (two), SET (condition-names, index data items),
INITIALIZE, DISPLAY, EVALUATE (two), IF, PERFORM VARYING, PERFORM TIMES, CALL with both phrases, SEARCH, ACCEPT; and by
hand READ INTO, WRITE FROM, RELEASE FROM and RETURN INTO inside a SORT, a size error with and without the phrase, CALL of
a missing program, STRING overflow with each phrase, and a WHEN phrase for a fatal condition.

Result:

- Disposition: as the general rule says in every cell. Left at 2023, finished at 2002 and 2014, left after RESUME and after a
  fatal condition at each; CALL and INVOKE have a rule of their own, which the sweep did not apply (section 4.1); the WHEN phrase and the USE procedure agree in all 60 cells compared; the NOT phrase is skipped
  wherever one was written.
- Two places where an emitter that identifies an operand where it uses it gives a wrong answer, both in the **order of
  identification**, both at 2002, 2014 and 2023:

| | Program | Identified where it is used | Expected | Citation |
|---|---|---|---|---|
| W1 | `UNSTRING U DELIMITED BY "," INTO X(TR(1)) X(TR(2)) X(TR(3)) ...`, the second subscript out of range | all three functions run, the first field is transferred, then the fatal procedure | two functions run, nothing is transferred | §2023:14.6.4, §2023:8.4.2.3.4 GR2, §2023:14.6.13.1.3 |
| W1 | the same deferred check in `ADD CORRESPONDING G1(TR(1)) TO G2(TR(2))`, `INSPECT ... TALLYING B(TR(1)) ... B(TR(2))`, `STRING ... INTO X(TR(1)) WITH POINTER B(TR(2))` | the later function runs before the fatal procedure | it does not run | the same; §2023:14.9.22.4 GR6 for INSPECT |
| W2 | `COMPUTE A B(TR(2)) = 100 / Z ON SIZE ERROR ...` with Z zero; the same without the phrase under EC-SIZE checking; `DIVIDE 100 BY Z GIVING A B(TR(2))` | the receiver's function runs, then the phrase or the fatal procedure | the receiver is never accessed, so its function does not run (with one receiver the compiler is right) | §2023:14.7.7 rule 4, §2014:14.7.6, §2002:14.6.6 |

W1's reading that the range check belongs to the subscript step of §2023:14.6.4 is this document's; the transferred
field does not depend on it. The identification step holds the tests of the operands' bounds (W1, `OperandIdentification.Test`), and an
arithmetic statement's initial evaluation is complete before a receiver is identified (W2, `ArithmeticEmitter`).

### 4.1 The matrix

`StatementForms.cs` declares each form: its COBOL text and its steps, each step with the rule that places it.
`TraceInterpreter.cs` cuts the steps at the interruption and applies the edition's rules for the handler. `InterruptionRules.cs`
holds the rules, each cited and quoted from each edition's own text. `InterruptionProgram.cs` packs the cells of an edition into
one compilation group, `InterruptionRun.cs` compiles and runs it once per back end, and `KnownFailures.cs` lists the cells an open
note explains. A listed cell must fail, so an entry whose defect is fixed fails the test until it is removed.

The points are: each operand raises a nonfatal condition; each subscript is out of range (fatal); the statement's own operation
meets its condition (size error, overflow, a missing program, at end, invalid key, a failed OPEN or CLOSE). The handlers are none, checking not
enabled, a USE procedure that completes normally, that executes RESUME AT NEXT STATEMENT or RESUME AT a procedure-name, and at
2023 a WHEN phrase. A fatal condition that ends the run unit is a run of its own, one for each form.

The rules it applies beyond the general one: CALL and INVOKE activate nothing when a condition exists in an argument (§2023:14.9.4.4 GR3a,
§2023:14.9.23.4 GR7a); a function or an inline method invocation whose argument meets a condition is not activated, and the statement is left (§2023:8.4.3.2.4 GR6a,
D-FUNCTION-NOT-ACTIVATED), whether a function in the argument raised the condition or the argument's own content did (EC-DATA-CONVERSION, a condition of the
statement's operation in the matrix); a report entry whose PRESENT WHEN condition has no value is absent and a SUM addend without one adds nothing (§2023:14.9.16.4 GR8,
§2023:13.18.54.4 GR9); ALLOCATE evaluates the number of characters before its RETURNING item (§2023:14.6.4 GR7); the checking of a condition a SOURCE
clause's operand raises is the GENERATE or TERMINATE statement's (§2023:7.3.25.4 GR6); RESUME AT NEXT STATEMENT in a procedure of a SORT leaves the SORT
(§2023:14.9.40.4 GR17). No cell is a known failure. The three back ends agree in every cell.

Results the text leaves open are declared with the form and not asserted: a condition-name series of SET when a member is left; the output
of WRITE, REWRITE and RELEASE FROM when the implicit MOVE is left; an arithmetic statement with a SIZE ERROR phrase when nothing
takes the condition; CALL, INVOKE and the activation of a function when checking is not enabled; whether the arguments after the interrupted one are evaluated;
RESUME AT NEXT STATEMENT and a WHEN phrase in a GENERATE or TERMINATE; whether a report item is presented whose operand's outermost function met the condition; a FREE operand interrupted with no handler at 2023.

## 5. Seventeen defects, by structural cause

"S1" to "S6" are the steps of section 9. "Impossible" means the structure leaves no place to make the mistake;
"matrix" means a generated cell of step S2 fails; "not affected" means the design neither prevents nor detects it.

| Note | Structural cause | Under this design |
|---|---|---|
| PB8012 | where control goes after a nonfatal procedure was not written as an edition rule at all; each raise site returned to its statement | impossible: the disposition function (S1) is the fix that landed, completed |
| PB8013 | the NOT phrase is emitted by each verb emitter; none asked whether a condition was handled | matrix (S2); impossible once the frame emits the gate from the declared phrases (S6) |
| PB8201 | the phrase's `try` enclosed the identification of the operands; "ceases" was not a disposition | matrix (S2); the cease half is S1, the phase boundary is derived at S5 |
| PB8121 | "each operand is a statement of its own" was not expressible; operands were staged ahead of the whole statement | matrix (S2); impossible at S6, the step list says it |
| PB8040 | a receiving operand was not referenced by the activating statement; role and identification were the emitter's business | impossible at S6 (the role is declared and the identification is derived); the matrix catches it only with a dynamic-capacity row |
| PB7912 | an operand's condition left the statement before its status was stored | matrix (S2, the handler displays the status); impossible at S6, the status step is declared |
| PB7904 | the order of two tests in the generated input-output check | matrix only (a DELETE FILE row with a warning status and each phrase) |
| PB8044 | inside one run-time body the condition was raised before the store | matrix only (state after RESUME) |
| PB7911 | the run time did not detect the condition for a record key | not affected |
| PB8060 | the storage claim was decided from the parse by a list of activation spellings | not affected |
| PB8062 | the landing asked for a dispatch frame in a method that has none | not affected |
| PB8063 | a report clause's condition was evaluated once for each consumer | not affected: a data division clause, not a statement |
| PB8071 | the span of a SORT was asked of the wrong fact | not affected |
| PB8080 | normal completion of a declarative was one rule for all editions | not affected: the handler's side, not the statement's |
| PB8101 | a method's GLOBAL declaratives were not asked | not affected |
| PB7951 | a slice's length in a CALL argument | not affected: not an interruption defect |
| PB810 | a reading of the text for status 46 | not affected: an adjudication; the matrix would record it |

Totals over 17: impossible at S1, 1. Caught by the matrix at S2 and made impossible only by the later steps, 5
(PB8013, PB8201, PB8121, PB8040, PB7912). Caught by the matrix only, 2. Caught at build, 0: none of the seventeen was a
statement that forgot to declare something. Not affected, 9.

Of the eight that are affected, five are about when an operand is identified or when a status is stored relative to
it; so are W1 and W2.

## 6. Alternatives

### 6.1 The full model

Every statement is a program in a small step language (identify, evaluate, store, operate, branch, repeat), and the
emitters for the 110 statement kinds are replaced by one interpreter of that language over the emit tree. Everything
about interruption then follows from the step list.

Rejected. UNSTRING, INSPECT, SEARCH, SORT, PERFORM VARYING, EVALUATE and the report writer need loops, data-dependent
branches and calls into run-time procedures; a step language that can say them is a second intermediate language beside
the emit tree, and the 61 verb emitters (which are where numeric stores, moves and input-output are made fast and
idiomatic) would be rewritten into it. The measured benefit does not pay for that: section 4 found the hand-written
statements right about disposition everywhere, and wrong about order in two families.

### 6.2 Leave the mechanisms, add the matrix

Keep every mechanism of section 3 and add the generated test of section 4, with expected values written by hand for
each cell.

This is most of the value and it is step S2. Alone it has two gaps. The expected value of each cell must come from
somewhere: written by hand, 28 forms x about 12 cells x 3 editions is a thousand expectations copied from output and
then trusted. And nothing makes a new statement kind appear in the matrix. Both gaps close when each form's expectation
is computed from a declared step list and the list is a required member of the bound statement. That is the reason for
the profile, and it is why the profile is data first and generated code only later.

### 6.3 The design of this document

The disposition as one function; the matrix; the profile as required data whose uniform parts the compiler consumes.
Section 7.

## 7. Target

### 7.1 The profile (layer: `compiler.bound`)

```csharp
/// Where the standard says an operand is identified.
public enum IdentifyAt
{
    StatementStart,   // §2023:14.6.4, the default
    BeforeFirstStore, // the sender of MOVE (§2023:14.9.25.4 GR1)
    AtAccess,         // a receiver of MOVE or of an arithmetic statement (§2023:14.7.7 rule 4 b)
    EachUse,          // PERFORM VARYING and UNTIL operands (§2023:14.9.28.4 GR12)
    AfterOperation,   // the INTO item of READ and RETURN
}

public enum OperandRole { Sending, Receiving, SendingAndReceiving, Control }

/// One operand position of a statement.
public sealed record OperandSlot(BoundOperand Operand, OperandRole Role, IdentifyAt When, RuleRef Rule);

/// One step of a statement, in the order of the standard.
public closed record StatementStep
{
    public sealed record Identify(OperandSlot Slot) : StatementStep;
    public sealed record Store(OperandSlot Receiver) : StatementStep;      // an effect a later interruption does not undo
    public sealed record Operation(OperationKind Kind) : StatementStep;    // the input-output operation, the activation, the transfer
    public sealed record Status(FileModel File) : StatementStep;           // §2023:9.1.13.1: before any phrase or procedure
    public sealed record Each(ImmutableArray<StatementStep> Body, RuleRef Rule) : StatementStep;   // repeated per receiver, per iteration
    public sealed record Opaque(string What, RuleRef Rule) : StatementStep;                        // section 8.9
}

public enum PhraseClaim { None, SizeError, AtEnd, InvalidKey, Overflow, Exception, EndOfPage }

public sealed record InterruptionProfile(
    ImmutableArray<StatementStep> Steps,
    PhraseClaim Positive,             // the condition class its phrase without NOT takes (item 1 of §2023:14.6.13.1.4)
    bool HasNotPhrase,
    StatementCompletion Completion)   // ByEdition | GoesOn(RuleRef) | IdentificationCeases(RuleRef)
{
    public static readonly InterruptionProfile None;   // a statement with no operand and no effect of its own: CONTINUE, EXIT, GO TO
}

public closed record BoundStatement
{
    /// Required. A statement kind that states none does not build.
    public abstract InterruptionProfile Interruption { get; }
}
```

Most of the 110 kinds share a handful of builders (`InterruptionProfile.Arithmetic(initial, receivers, sizeError)`,
`.Io(file, into, positive, hasNot)`, `.Series(members)`), which the verb binder calls with the operands it already
holds. The binder nodes that are not statements of the source (`BoundSequence`, `BoundHoldValue`, `BoundIdentify`,
`BoundEcChecked`, `BoundReceiverBrackets`) forward to their inner statement or return `None`.

`RuleRef` is a citation per edition. Where editions differ in a step, the builder takes the edition; no such difference
was found in section 2.1 between 2002, 2014 and 2023, and 1985 was not read for it.

### 7.2 The disposition (layer: run time) and the form `NonfatalOutcome` is to have

The function is one already, and holds the rule of an arithmetic statement that ceases. What remains is the types of its inputs.

```csharp
/// What a condition's own rule says of the interrupted operation (today the private enum AfterProcedure).
/// It is a column of ExceptionCatalog, beside the fatality of Table 13.
public enum ConditionCompletion { ByStatement, GoesOn, GoesOnAfterResumeNext, GoesOnEitherWay }

/// What the statement's own rule says; set by the guard from InterruptionProfile.Completion,
/// carried in CheckingFlags.Statement beside the statement context that is already there.
public enum StatementCompletion : byte { ByEdition, GoesOn, IdentificationCeases }

public enum StatementPhase : byte { Identifying, Operating }

/// The one rule. `selected` is the selection's DispatchResult; the answer is a DispatchResult:
/// ResumeNext when the statement is left, `selected` when it goes on.
private int NonfatalOutcome(int selected, ConditionCompletion condition)
{
    if (DispatchResult.IsTransfer(selected)) return selected;
    if (selected is DispatchResult.NoHandler)
        return _checking.Statement is { Completion: IdentificationCeases, Phase: Identifying } && condition is not (GoesOnAfterResumeNext or GoesOnEitherWay)
            ? DispatchResult.ResumeNext : selected;             // §2023:14.7.5 p2 names no handler
    bool resumedNext = selected == DispatchResult.ResumeNext;
    NoteHandledNonfatal();                                      // the NOT phrase, every edition
    if (resumedNext)
        return condition is GoesOnAfterResumeNext or GoesOnEitherWay ? DispatchResult.HandledNonfatal : selected;
    var statement = _checking.Statement.Completion;
    if (statement == IdentificationCeases && _checking.Statement.Phase == Identifying)
        return condition == GoesOnAfterResumeNext && !Leaves ? selected : DispatchResult.ResumeNext;   // §2023:14.7.5 p2
    if (condition is GoesOn or GoesOnEitherWay || statement == GoesOn) return selected;
    return Leaves ? DispatchResult.ResumeNext : selected;       // §2023:14.9.49.4 GR13a against the 2002 and 2014 item 2
}
private bool Leaves => DialectBehaviors.IsActive(DialectBehavior.NonfatalProcedureLeavesTheStatement, Edition);
```

Callers: `NonfatalIfEnabled` (the run time's raises) and `NonfatalOutcomeOf` (emitted raises, which pass
`ByStatement`), as today. Each throws `RaiseResumeSignal` or lets the landing transfer when the answer is not "goes on".

What this merges and removes:

- The public flag `IdentificationEndsStatement` goes. "Ceases" is one more reason for the answer `ResumeNext`, decided
  inside `NonfatalOutcome`, after the handled count.
- `OperandIdentificationPhase` stays as the emitter of the phase mark, and writes `StatementPhase` instead of a flag of
  its own. `OperandIdentificationPhase.Operating` is the phase change.
- `NonfatalGoesOnChecking` and `EcCheckingEmitter.GoesOnAfterNonfatal`'s list of names go; the guard writes
  `StatementCompletion` from the profile.
- `AfterProcedure` becomes the public `ConditionCompletion` column of the catalog.
- An implicit change past the expected capacity goes on at 2014 (`pb8201_table_overflow_continues`), and at 2023 the
  statement is left (`pb8201_table_overflow_at_2023`). The same split holds for the content of an operand whose conversion
  fails (`pb8201_conversion_of_operand_content`, `pb8201_conversion_of_operand_content_at_2023`).
- With checking enabled and **no** handler the arithmetic statement ceases too: the condition "is processed as defined for
  that exception condition and execution of the arithmetic statement ceases" (§2023:14.7.5 p2) names no handler
  (D-SIZE-ERROR-IN-IDENTIFICATION).

`HandledWarning` stays a separate entry: a successful input-output statement has nothing left to leave. It calls the
same `NoteHandledNonfatal`.

### 7.3 The frame (layer: lowering)

One component, `StatementFrame`, built from `BoundEcChecked.Info` and the inner statement's profile, owns what
`EmitChecked`, `EmitGatesOrInner`, `EmitGatesWithin`, `EmitArgOrPlain`, `WithStatusStores`, `NothingHandled` and
`OperandIdentificationPhase` own between them today. It is created only for a `BoundEcChecked`, so an unchecked
statement emits what it emits now.

- From `Positive` and `HasNotPhrase`: the NOT gate. A verb emitter hands the frame its phrase bodies and gets the
  branch; it cannot emit a NOT phrase without the gate.
- From `Completion`: the `StatementCompletion` the guard writes.
- From `Status` steps: the status store ahead of every selection in the statement (today `PendingStatusStores`,
  keyed by `IoStatements.IoOperation`).
- From `Identify` steps (steps S5 and S6, per family): the identification code, in declared order, each identifier
  complete (its functions, then its subscripts **with their range checks**, then its length and reference
  modification) before the next begins. The verb emitter receives `IdentifiedOperand` values and has no other way to
  obtain a place for a declared slot; an `AtAccess` or `EachUse` slot is identified where the emitter asks for it.

### 7.4 Derived, and written by hand

| Derived from the profile | Written by hand |
|---|---|
| the guard's `StatementCompletion`; the NOT gate; the status-before-handler stores; the phase mark; the order and completeness of identification (per family, S5 and S6); the expected trace of every matrix cell | the stores and the operation of each statement (the verb emitters); the body of each run-time raise; the selection of a declarative or WHEN phrase; SORT and MERGE procedures; the report writer's presentation; the step list itself, with its citations |

### 7.5 Editions

An edition changes three things, each in one place: the disposition (`DialectBehavior` members read inside
`NonfatalOutcome` and the declarative-completion rule), the conditions and handlers that exist (the catalog and the
grammar), and, where a statement's text differs, the step list its builder returns. No edition flag is read by a verb
emitter for an interruption question.

### 7.6 Deleted

`AfterProcedure` as a column of its own; `NonfatalGoesOnChecking`; `EcCheckingEmitter.GoesOnAfterNonfatal`;
`IdentificationEndsStatement`; the `is IArithmeticStatement` and
statement-name tests in the guard; at S5 and S6, for each migrated family, its `PlaceIdentification.SenderFirst` calls,
its binder `Hoist` calls for operands of declared slots, and `BoundStatement.OperandEvaluation`.

## 8. The hard statements, worked

Steps are written `I(x)` identify, `S(x)` store, `Op`, `St` status, `Each[...]`.

### 8.1 COMPUTE with several receivers and SIZE ERROR

`COMPUTE A B(F(2)) C = F(1) + 4 ON SIZE ERROR ... NOT ON SIZE ERROR ...`

Steps: `I(F(1))`, `Op(evaluate)`, `Each[ I(receiver) S(receiver) ]`. `Positive = SizeError`, `HasNotPhrase`,
`Completion = IdentificationCeases`. Phase: `Identifying` during every `I`, `Operating` during `Op` and `S`.

- F(1) raises a nonfatal condition, handled: ceases at every edition; nothing stored, neither phrase.
- The division in `Op` is by zero: no receiver is identified (`I(B(F(2)))` belongs to `Each`), no store,
  the SIZE ERROR phrase, no WHEN and no declarative.
- F(2) raises after A is stored: A keeps its value, the statement ceases, C is not stored, neither phrase runs.
- A overflows, C fits: A unchanged, C stored, then the phrase.

The matrix computes each expected trace by cutting the step list at the interruption.

### 8.2 UNSTRING

`UNSTRING U DELIMITED BY D(F(1)) INTO X(F(2)) DELIMITER IN Y(F(3)) COUNT IN N(F(4)) X(F(5)) WITH POINTER P TALLYING T`

Steps: `I(U) I(D) I(X1) I(Y1) I(N1) I(X2) I(P) I(T)`, then `Each[ S(X) S(Y) S(N) ]`, `S(P) S(T)`. Every `I` is at
`StatementStart`: no edition read has another rule. Each `I` is complete, the
range check of its subscripts included, so the check of `I(X2)` is in the first eight steps and no `S` precedes it (W1).

### 8.3 CALL with ON EXCEPTION and an argument that raises

`CALL "P" USING BY CONTENT E(F(1)) BY REFERENCE B(F(2)) ON EXCEPTION ... NOT ON EXCEPTION ...`

Steps: `I(E) I(B)` (B has role `Receiving`: the identification references the element, PB8040), `Op(activate)`.
`Positive = Exception` claims the activation's own conditions (EC-PROGRAM-NOT-FOUND and its siblings) and not the
arguments'. F(2) raises a nonfatal condition: P is not called at any edition, handled or not, and both phrases are skipped
(§2023:14.9.4.4 GR3a, §2014:14.9.4.3 GR3a, §2002:14.8.4.3 GR3a), so the completion of `I` in a CALL is "ends the statement", as it is with a SIZE ERROR phrase. A condition P propagates is raised in `Op`: the applicable statement is the
CALL (§2023:14.9.33.4 GR2).

### 8.4 READ INTO with INVALID KEY and a USE procedure

Steps: `I(key)`, `Op(read)`, `St(F)`, `I(into)` at `AfterOperation`, `S(into)`. `Positive = InvalidKey`.

- Status 23: `St` precedes everything; INVALID KEY takes the condition and no USE procedure runs (§2023:9.1.13.1).
- No phrase for the status raised: the USE procedure sees the status; afterwards the statement is left at every edition
  (GR12 or GR7 of each USE statement).
- The INTO identifier raises a nonfatal condition: the record is read and the status is 00 in the procedure (observed);
  at 2023 the move and NOT INVALID KEY do not happen; at 2014 the move happens and the NOT phrase is skipped.

### 8.5 SET of a capacity

`SET CAPACITY OF T TO N`. Steps: `I(N)`, `S(capacity)`. The condition EC-BOUND-SET has `ConditionCompletion =
GoesOnEitherWay`: the statement's profile says nothing special, the catalog row does, and `NonfatalOutcome` reads it.
The order "raised before the change, the change survives" is inside one run-time body and is the matrix's to check
(PB8044's class).

### 8.6 SORT with a declarative during its procedures

Steps: `Opaque("the sort: input procedure, sort, output procedure, implicit OPEN, READ, WRITE, CLOSE", §2023:14.9.40)`.
The statements inside the procedures are statements with profiles of their own; a nonfatal condition in a RELEASE
leaves that RELEASE (observed) and the SORT goes on. What a fatal condition or a declarative that does not complete
normally does to the SORT is the SORT's own rule (§2023:14.6.13.1.3 item 2), read by
`DialectBehavior.SortMergeStatementDisposesItsFatalConditions`, and stays hand-written.

### 8.7 PERFORM VARYING

`PERFORM VARYING A FROM F(1) BY F(2) UNTIL A > F(3) ... END-PERFORM`. Steps: `I(F(1)) I(A) S(A)`, then
`Each[ I(condition operands) ; body ; I(F(2)) I(A) S(A) ]`, every `I` at `EachUse`. An interruption in the k-th test
leaves the PERFORM with A as the last augment set it (observed at 2023: a condition in the BY operand after one
iteration leaves A at 1). At 2002 and 2014 the loop goes on and the procedure runs again at each test (observed). The
body's statements are not steps of the PERFORM.

### 8.8 An inline PERFORM with WHEN handlers

The PERFORM itself has `InterruptionProfile.None`: it has no operands. Its WHEN phrases are handlers, selected by the
rules of the USE statement (§2023:14.9.28.4 GR17), and the statement that is left is the lowest-level statement of
imperative-statement-1 in which the condition was raised. So the profile that matters is that inner statement's, and
`NonfatalOutcome` gives the same answer for a WHEN phrase as for a USE procedure (observed in 60 cells). After a fatal
condition the WHEN statement runs and the run unit ends; FINALLY is not executed (observed).

### 8.9 Escape hatches

`StatementStep.Opaque` is the only one. A statement uses it for a part whose order the standard leaves to the
statement's own procedure or to the implementor. Expected users, counted by reading the statement list and not yet by
writing the profiles: SORT, MERGE, table SORT (3); GENERATE, TERMINATE, INITIATE, SUPPRESS (4); SEARCH ALL (1); the
activation part of CALL, INVOKE and the two universal invocations (4, opaque only in `Op`); the communication and
message statements (5); screen ACCEPT and DISPLAY (2); VALIDATE (1). About 20 of 110 kinds, of which 4 are opaque only
in one step. The matrix has hand-written expectations for an opaque step or none. If the count passes 30, see
section 10.2.

## 9. Migration

One chunk branch. Each step is separately landable and behavior-neutral unless it names what it fixes.

| Step | What | Proof | Size | Model |
|---|---|---|---|---|
| S1 | The disposition function of section 7.2: `ConditionCompletion` in the catalog, `StatementCompletion` and `StatementPhase` in the statement context, in place of `AfterProcedure`, `NonfatalGoesOnChecking` and `IdentificationEndsStatement` | the PB8012, PB8013 and PB8201 conformance cases at each edition, `CheckedConditionTests` | 8 files, about 250 lines | Opus |
| S2 | The interruption matrix: a table of statement forms with tracing operands, a generator, a small interpreter that cuts a form's step list at the interruption to give the expected trace, run at 2002, 2014, 2023 on three back ends (section 4.1). The step lists live in the test project at this step. Rows at 1985 for the phrases and USE AFTER ERROR are not part of it | the test itself; the prototype's 28 forms must reproduce `probes/p1.cmp.txt` | 6 files, about 1,000 lines for 120 forms | Sonnet for the forms, Opus for the interpreter |
| | **Smallest prefix worth doing alone: S1 and S2.** | | | |
| S3 | `InterruptionProfile` as the required member of `BoundStatement`; the phrases and completion parts are read by the guard (the name list and the flags of section 7.6 go); the step lists move from the test project to the binders, and the matrix reads them from the bound tree | emitted C# byte-identical for the conformance population except the removed flag writes; the matrix | about 30 files, about 700 lines | Opus |
| S4 | An arithmetic statement identifies a receiver after its initial evaluation (W2), in `ArithmeticEmitter` | the W2 matrix cells; `pb8291_receiver_after_a_size_error_of_the_initial_evaluation` | done | Opus |
| S5 | The range check is part of the identification (W1): the binder's identification step holds the tests of its operands' bounds and places them where each operand is written (`OperandIdentification.Test`, `OperandOrder.Sequence.Identified`). The generated form, `StatementFrame` emitting identification from the step list, stands on the evidence of section 10.2 | the W1 cells; `pb8290_bounds_are_tested_at_identification`; emitted C# identical for a compilation group that enables none of the three conditions | done, in the binder | Opus |
| | **Stop here unless the matrix or a new defect shows a wrong order in another family.** | | | |
| S6 | The other families, one commit each: MOVE, SET and INITIALIZE; input-output with the status step and the NOT gate; CALL and INVOKE; control statements | emitted C# identical per family, or the named defect | about 40 files, about 2,000 lines | Sonnet, reviewed by Opus |
| S7 | Remove what S5 and S6 leave unused (section 7.6) | build; the matrix | about 20 files, about 300 lines removed | Sonnet |

Order: S1, S2, S3, S4, S5; then S6 and S7 only on evidence. S4 can precede S3.

## 10. Risks, and what would show the design wrong

### 10.1 Risks

- The step lists are written by people from the text, 110 of them. A wrong list gives a wrong expectation; the matrix
  then fails against a right compiler, which is noticed, or agrees with a compiler that is wrong in the same way, which
  is not. Each `Identify` step carries its citation so a reviewer can check it against one sentence.
- Between S3 and S5 the compiler holds step lists it does not generate code from. They can only drift as far as the
  matrix lets them, and the matrix covers the forms it has.
- The matrix needs an operand that can raise in each position. Positions that accept no identifier with a function or a
  subscript (a file-name, a procedure-name) have no cell.
- S1 changes the run time's public surface (`PublicAPI.Unshipped.txt`, the flag in `CheckingFlags`) while two branches
  are open on it. It should be the merge, not a third change beside the two.
- W1's fix moves a range check earlier in every statement of the family. A program that relied on a field being
  transferred before the failing subscript sees a different result; it is the result the text gives.

### 10.2 Evidence that would show it wrong

- The matrix finds no order defect that the binder's identification step cannot state: then the generated form of S5 is
  not worth its size. That is the case: W1 is stated by the step itself and ALLOCATE's order by `OperandOrder.Sequence`.
- More than 30 statement kinds need `Opaque`: the step list is too weak a description, and the profile should shrink to
  phrases and completion (S3 without step lists), with the matrix expectations written by hand for the rest.
- A statement whose order differs by edition in a way a builder parameter cannot say.
- The matrix's run time passes a few minutes per back end, so that it leaves the targeted gate.

### 10.3 The design attacked

1. *"The nonfatal rule is already one function. S1 renames things."* Partly true, and the measurement says so: the
   disposition was right in every cell. What survives: the function's inputs arrive today as a private enum, a
   run-time flag set from a list of three statement names, an edition flag and, in the other branch, a second flag and
   a second throwing function. Two sessions wrote the same rule twice in a week. S1 is small and is owed as the merge
   in any case.
2. *"Nine of seventeen defects are not affected, and none would have failed the build."* True, and section 5 says it.
   The "does not build" property guards the future (a new statement, a new edition's statement), not this history. It
   costs one abstract member. It is not the reason to do the work; the matrix is.
3. *"W1 and W2 are two small fixes. A profile for 110 statements to fix two bugs is the full model by stealth."* The
   answer is the stop after S5 and the first line of section 10.2. The profile's phrases and completion parts replace
   code that exists (the name list, the flags, the NOT gate called by hand); only the step lists are new, and they are
   the matrix's oracle whether or not any code is generated from them.
4. *"A declared order the compiler does not use will lie."* Between S3 and S5, yes, where the matrix has no cell. The
   alternative, expectations copied from output, lies in the same places and also where the matrix has cells.
5. *"Run-time raises are CLR exceptions thrown from deep inside a body. No step list sees inside a body."* Correct.
   PB8044 and PB7911 are that class and the table says "matrix only" or "not affected". The design does not claim them.
6. *"The handler's side has as many defects (PB8080, PB8101, PB8071) and is not in the design."* Correct. Normal
   completion of a declarative, GLOBAL declaratives and the span of SORT are rules about the handler and the run unit.
   They need their own table of the same kind as section 2.4; this document does not design it.
7. *"Ordinary programs."* Nothing is emitted for a statement without `BoundEcChecked`, before or after. The profile is
   compile-time data: one allocation per bound statement, most of them the shared `None`.

What survived: S1, S2 and the phrases-and-completion half of S3 stand against every attack above. The step lists stand
as the matrix's oracle. Generated identification (S5, S6) stands only on evidence, family by family.

## 11. Earlier decisions

- `DESIGN-binder-bound-tree.md`: extended. `BoundStatement` gains one required member; `BoundSequence.OwnScope`,
  `BoundHoldValue`, `BoundIdentify` and `StatementBinder.ImplicitStatement` stay as the binder's means and, per family
  at S5 and S6, stop being called for the operands of declared slots.
- `DESIGN-emit-tree.md` section 9 (the raise sites as emit-tree nodes): extended. `StatementFrame` is a lowering
  component above the same nodes; the three back ends still consume one emit tree and none of them learns of the
  profile.
- `DESIGN-runtime-library.md`: `ExceptionState.cs` (2,909 lines) is not split by this design. `ConditionCompletion`
  joins `ExceptionCatalog`; the two flags leave `CheckingFlags`.
- `DESIGN-edition-framework.md`: unchanged. `DialectBehavior` members stay the edition's voice; fewer places read them.
- `DESIGN-architecture-review.md`: nothing replaced.
- Determinations `D-NONFATAL-PROCEDURE-COMPLETION`, `D-SIZE-ERROR-IN-IDENTIFICATION` and `D-IO-EVALUATED-CONDITION`
  stand. S1 limits the second to 2002 and 2014 where the handoff says so. Two readings of this document want a
  determination when their steps are done: the range check as part of the subscript step (W1), and what a condition-name
  series of SET does after a member is left. For INITIALIZE, FREE, OPEN and CLOSE the rule itself says that execution
  resumes at the next member.

## 12. Not checked

- 1985: no clause was read for this document. COBOL-85 has no checking to turn on; its USE AFTER ERROR procedures, AT
  END, INVALID KEY, SIZE ERROR, OVERFLOW and ON EXCEPTION phrases are in scope and were neither read nor probed.
- 2002 and 2014 cells marked "not checked" in section 2; the 2014 and 2002 fatal lists were read, not cite-checked.
- Forms the matrix does not have: VALIDATE, screen ACCEPT and DISPLAY, SEND, RECEIVE, propagation across a CALL, exception objects,
  GLOBAL declaratives, EC-DATA-CONVERSION, EC-BOUND-OVERFLOW, indexed files.
- Observed and not adjudicated: with EC-SIZE checked and no phrase, `COMPUTE A C3 = 100` stores C3 and then runs the
  fatal procedure for A (§2023:14.7.7 rule 4 b against §2023:14.6.13.1.3); a WRITE whose FROM identifier raises leaves
  the FILE STATUS item untouched.
- The counts of section 3 are text searches. The number of emitted `Select` call sites is a lower bound. No call graph
  was built, and `ExceptionState.cs` was read in parts.
- The step lists of section 8 were written from the text and the probes; none was compiled. The count of opaque
  statements in section 8.9 is an estimate.
- The probed compiler is the `followup-2023` Release build, not a build of this tree.
- Determination files under `docs/conformance/` were not opened; they are named from the work notes and the handoff.
