# DESIGN: what happens when a statement is interrupted

Scope: the execution of one procedure division statement that meets an exception condition: which operands have been
identified and in what order, which effects have happened, which phrases run, what status is visible, and where control
goes after a conditional phrase, a WHEN phrase, a USE procedure, RESUME, propagation or termination. This document
states the rules of the standard, where the compiler decides each question, the test that holds the two together, and
what that test does not cover.

## 1. The design

There is no one model of statement execution from which the code of every statement is derived (section 6.1). Two things
carry the rules:

1. **One disposition function (S1).** "A condition was raised here, a handler answered this: what now" is one total function
   in the run time, `ExceptionEngine.NonfatalOutcome`, over five inputs: the condition's own rule, the statement's own rule,
   the phase of the statement (identifying its operands, or operating), the handler's answer, and the edition (section 7.2).
2. **An interruption matrix as a test (S2)**: statement form x interruption point x handler x edition x back end, generated,
   with the expected trace computed from a declared step list for each form. It is
   `tests/WiseOwl.Cobol.Tests.Conformance/Interruption/` (section 4.1).

The identification order, the stores and the operation of each statement are written by hand in its verb binder and its
verb emitter; the matrix checks them.

## 2. The rules

Each edition is cited from its own text. A cell without a citation for an edition was not checked for that edition.
"Left" means control goes to the implicit CONTINUE after the statement and the statement does nothing more. "Finishes"
means the statement goes on from the point of the interruption as if the condition had not been raised.

### 2.1 Order of evaluation

| Rule | 2002 | 2014 | 2023 |
|---|---|---|---|
| The steps of identifying one identifier, in order: locale, function, inline invocation, subscript, property, length, reference modification; a step that needs another identifier or an expression evaluates it in full first | §2002:14.5.4 | §2014:14.6.4 | §2023:14.6.4 |
| Default: "the identifiers within a statement are evaluated in left to right order as the first operation of the execution of that statement" | §2002:14.5.4 | §2014:14.6.4 | §2023:14.6.4 |
| A subscript out of range sets EC-BOUND-SUBSCRIPT (fatal) | §2002:8.4.1.2.3 GR1b | §2014:8.4.1.2.3 GR1b | §2023:8.4.2.3.4 GR2 |
| MOVE: the sender is identified once, before the first move; each receiver "immediately before the data is moved to the respective data item" | §2002:14.8.24.3 GR1 | §2014:14.9.24.3 GR1 | §2023:14.9.25.4 GR1 |
| Arithmetic: the identifiers of the initial evaluation at the start; each receiver "as each data item is accessed"; a size error in the initial evaluation changes no receiver; a size error in one store leaves that receiver and "processing proceeds to the next resulting data item to the right" | §2002:14.6.6 | §2014:14.7.6 | §2023:14.7.7 |
| INSPECT: every identifier once, first | §2002:14.8.21.3 GR5 | §2014:14.9.21.3 GR6 | §2023:14.9.22.4 GR6 |
| INITIALIZE: "as if a separate INITIALIZE statement had been written for each identifier-1 in the same order" | §2002:14.8.19.3 GR3 | §2014:14.9.19.3 GR3 | §2023:14.9.20.4 GR3 |
| PERFORM VARYING and UNTIL: an induction variable each time it is set or augmented, a FROM or BY operand each time it is used, the operands of a condition "each time the condition is tested" | §2002:14.8.27.3 GR9 | §2014:14.9.27.3 GR9 | §2023:14.9.28.4 GR12 |
| SEARCH: "Any subscripting specified in a WHEN phrase is evaluated each time the conditions in that WHEN phrase are evaluated"; the item of the VARYING phrase by the default | §2002:14.8.34.3 GR1 | §2014:14.9.34.3 GR1 | §2023:14.9.37.4 GR1 |
| CALL evaluates its arguments first; EVALUATE its selection subjects, then its objects as they are compared; IF the operands of a connected condition left to right; a receiver of SET immediately before it is changed | §2002:14.8.4.3 GR3a, §2002:14.8.12.3 GR3 and GR4, §2002:8.8.4.3 GR1, §2002:14.8.35.3 GR2 | §2014:14.9.4.3 GR3a, §2014:14.9.12.3 GR3 and GR4, §2014:8.8.4.3 GR1, §2014:14.9.35.3 GR2 | §2023:14.9.4.4 GR3a, §2023:14.9.13.4 GR3 and GR4, §2023:8.8.4.13 GR1, §2023:14.9.39.4 GR2 |
| ACCEPT, CANCEL, RECEIVE, UNSTRING, STRING: no rule of their own was found in the 2023 text | — | — | default |
| Which condition selects, when several occur: "the first one that occurs in the order of evaluation of the statement" for a format 3 USE; otherwise "the one that is set to exist is undefined" | §2002:14.8.45.3 GR11, §2002:14.5.12.1 p4 | §2014:14.9.45.3 GR11, §2014:14.6.12.1 p4 | §2023:14.9.49.4 GR11, §2023:14.6.13.1.1 |

### 2.2 A nonfatal condition

| Case | 2002 | 2014 | 2023 |
|---|---|---|---|
| Checking not enabled | goes on as the statement's rule says, else as if no condition (§2002:14.5.12.1.3) | the same (§2014:14.6.12.1.3) | "execution continues as if the exception did not occur" unless a specific rule (§2023:14.6.13.1.4) |
| Enabled, the statement has a conditional phrase without NOT | the phrase runs, as the statement's rules say; nothing else (item 1) | the same (item 1) | the same (item 1) |
| Enabled, a WHEN phrase of a containing PERFORM names it | no such phrase | no such phrase | the WHEN statement runs, no USE procedure runs, a NOT phrase is not executed (§2023:14.6.13.1.4 item 2); then the statement is left (§2023:14.9.28.4 GR20) |
| Enabled, a USE procedure applies and completes normally | the statement **finishes**: "execution continues as specified in the statement for normal execution"; its NOT phrase is not executed (§2002:14.5.12.1.3 item 2) | the same (§2014:14.6.12.1.3 item 2) | the statement is **left**: "control is returned to an implicit CONTINUE statement following the statement whose execution caused the exception" (§2023:14.9.49.4 GR13a); its NOT phrase is not executed (§2023:14.6.13.1.4 item 3) |
| The same, the USE statement names an EC-I-O name | after the procedure, control goes to "the next executable statement following the input-output statement" (§2002:14.8.45.3 GR12) | the same (§2014:14.9.45.3 GR12) | the same (§2023:14.9.49.4 GR12) |
| Enabled, no phrase and no procedure | "Execution of the statement continues as specified in the rules for that statement" (item 3) | the same (item 3) | the same (item 4) |
| An exception object from EXIT or GOBACK, a USE procedure of the activating element completes normally | the same words (§2002:14.5.12.1.4) | "execution continues as specified in the activating statement for normal execution" (§2014:14.6.12.1.4) | the same words: the activating statement finishes (§2023:14.6.13.1.5) |
| Any condition while an arithmetic statement with a SIZE ERROR phrase identifies its operands | it is processed as its own rule says "and execution of the arithmetic statement ceases" (§2002:14.6.4) | the same (§2014:14.7.4) | the same (§2023:14.7.5) |
| Any condition while the arguments of a CALL or INVOKE are evaluated, handled or not | "no program is called" (§2002:14.8.4.3 GR3a); "no method is invoked" (§2002:14.8.22.3 GR7a) | the same (§2014:14.9.4.3 GR3a, §2014:14.9.22.3 GR7a) | the same (§2023:14.9.4.4 GR3a, §2023:14.9.23.4 GR7a) |
| Any condition while the arguments of a function or of an inline method invocation are evaluated, handled or not | "no function is activated" (§2002:8.4.2.2.3 GR5a), so the reference has no value and the statement is **left** (D-FUNCTION-NOT-ACTIVATED) | the same (§2014:8.4.2.2.3 GR6a) | the same (§2023:8.4.3.2.4 GR6a) |
| The same in a clause of a report, during a GENERATE or TERMINATE | the statement goes on with "the next report item, line, or report group" (§2002:14.8.15.3 GR8, §2002:14.8.42.3 GR5): the item, the conditional entry or the addend without a value is left out | the same (§2014:14.9.15.3 GR8, §2014:14.9.42.3 GR5) | the same (§2023:14.9.16.4 GR8, §2023:14.9.46.4 GR5) |
| The condition's or the statement's own rule says what follows (EC-BOUND-OVERFLOW after RESUME AT NEXT STATEMENT, EC-BOUND-SET, SET SIZE, an empty THROUGH range, GENERATE, TERMINATE, VALIDATE) | — | not checked | that rule wins: §2023:8.5.1.9.6 GR1; determination D-NONFATAL-PROCEDURE-COMPLETION lists the others with their rules |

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

### 2.5 Two readings

**"At 2023 a statement is left after its nonfatal USE procedure completes normally; 2002 and 2014 finish it."** It
holds, with three limits:

- The 2023 text has two sentences. §2023:14.6.13.1.4 item 3 says "execution continues as specified in the rules for
  normal execution"; §2023:14.9.49.4 GR13a says where. Reading GR13a as the rule item 3 refers to is a reading, not the
  only one; §2023:14.9.28.4 GR20 says the same of a WHEN phrase in plain words, and the two handlers should not differ.
  The 2014 and 2002 USE statements have no rule 13 (format 3 ends at GR12), so "finishes" is the only text they have.
- A USE procedure for an EC-I-O name leaves the input-output statement at every edition (GR12 of each).
- An exception object finishes the activating statement at every edition, 2023 included (§2023:14.6.13.1.5), unless a rule
  of section 2.2 ends the statement while its operands are identified.

**"After a handled condition NOT ON EXCEPTION is not executed."** It holds at 2002, 2014 and 2023 for a USE procedure,
and at 2023 for a WHEN phrase as well (§2023:14.6.13.1.4 item 2: "is also not executed"). At 2023 it has work to do only
where the statement goes on (section 2.2, last row) and for a warning status of a successful input-output statement.

## 3. What exists

### 3.1 Who decides which question

| Question | Where it is decided | Shared or per statement |
|---|---|---|
| Is a guard emitted at all | `EcNameSetBinder.EcWrap` wraps the statement in `BoundEcChecked` when a condition is enabled at it, or when a condition its operands' activations propagate would end it; `EcCheckingEmitter.EmitChecked`, `EmitGatesOrInner` and `EmitGatesWithin` (`Lowering/EcCheckingEmitter.cs`) emit the gates and catches | shared; one creation site, every statement |
| A fatal condition the run time detects | `ExceptionEngine.RaiseIfEnabled` throws `CobolFatalException`; the guard's catch selects and applies the default | shared |
| A nonfatal condition the run time detects | the same `ExceptionEngine.RaiseIfEnabled` selects in place and returns, or throws `RaiseResumeSignal` | shared |
| A condition an emitted site raises (RAISE, a propagated condition, CALL, SEARCH, CONTINUE, messaging) | `ConditionRaiseEmitter.Select`, and `SelectObject` for an exception object | shared function, per-statement call |
| Where control goes after a nonfatal procedure | `ExceptionEngine.NonfatalOutcome`, with the inputs of section 7.2 | one function; the statement's part is a list of names |
| The same for a successful input-output statement with a warning | `ExceptionEngine.HandledWarning`, from the generated `__IoCheckEc` | a second path |
| The same during the identification of an arithmetic statement, a CALL or an INVOKE | `ExceptionEngine.NonfatalOutcome`, by the flag `IdentificationEndsStatement` (`EcStatementInfo.Identification`, an `IdentificationRule`); `ObjectOutcomeOf` for an exception object; `OperandIdentificationPhase`; `ArgumentOutcomeOf` and `ArgumentObjectOutcomeOf` for a step of an argument of a function or an inline method invocation (`BoundStatement.ArgumentEvaluation`), known where the pickup is emitted; the count `ArgumentDepth` for EC-DATA-CONVERSION of a content an argument reads, kept by `ArgumentConditions` | the same function |
| What goes on without the value | every raise site answers `DispatchResult.NoValue`; a statement's landing falls through to the next statement, and `ReportClauseEmitter.WithoutValue` leaves the placement, the PRESENT WHEN condition, the VARYING counter, the SUM addend or the CODE evaluation | one answer, decided where the value is asked for |
| The NOT phrase after a handled condition | `ActivationContext.HandledNonfatals`, compared by `EcCheckingEmitter.NothingHandled`; asked through `ConditionalPhrase` | shared helper, called by each verb emitter that has a NOT phrase |
| The SIZE ERROR phrase | `SizeErrorScope` | the arithmetic family |
| The I-O status before a handler | `EcCheckingEmitter.WithStatusStores`, `ConditionRaiseEmitter.PendingStatusStores`, `IoStatements.IoOperation` | shared for the statement kinds that function lists |
| When an operand is identified | the binder stages evaluations ahead of the statement (`OperandEvaluationWindow`), holds an operand that a later activation would overtake (`OperandOrder.Sequence`), identifies items once and tests their bounds there (`OperandIdentification`, `BoundIdentify`), and splits a statement into one per operand (`StatementBinder.ImplicitStatement`); lowering orders a sender before its receiver (`PlaceIdentification.SenderFirst`), and `ArithmeticEmitter` identifies a receiver after the initial evaluation | **per statement, in two layers** |
| Edition differences | `DialectBehavior` members (section 7.5) | flags |

### 3.2 What forces agreement

- The disposition after a nonfatal procedure is forced by construction for every raise that goes through
  `RaiseIfEnabled` or `ConditionRaiseEmitter.Select`: both call `NonfatalOutcome`.
- The fatal default is forced by construction: `Select` is the one place it is written.
- Fatality and the checking bit of each run-time raise are the condition's catalog row (`CheckedConditionTests`).
- The NOT-phrase gate and the order of identification are forced by the matrix, for the forms it has. A statement with a NOT
  phrase whose emitter does not go through `ConditionalPhrase`, or one that identifies its operands in another order, is
  caught only when the matrix has a form for it.
- Nothing requires a new statement kind to have a form in the matrix.
- "Goes on after a nonfatal procedure" for a statement is a string comparison on the statement's name
  (`EcCheckingEmitter.GoesOnAfterNonfatal`).

### 3.3 Cost to an ordinary program

A statement at which nothing is enabled, and which no propagated condition can end, gets no `BoundEcChecked`, no gate and no
catch. The tests of the operands' bounds are part of the identification only in a compilation group that enables one of the
conditions they set (`DataBinder.OperandBoundsChecking`).

## 4. The test

### 4.1 The matrix

`StatementForms.cs` declares each form: its COBOL text and its steps, each step with the rule that places it.
`TraceInterpreter.cs` cuts the steps at the interruption and applies the edition's rules for the handler. `InterruptionRules.cs`
holds the rules, each cited and quoted from each edition's own text. `InterruptionProgram.cs` packs the cells of an edition into
one compilation group, `InterruptionRun.cs` compiles and runs it once per back end, and `KnownFailures.cs` lists the cells an open
note explains; it lists none. A listed cell must fail, so an entry whose defect is fixed fails the test until it is removed.

The points are: each operand raises a nonfatal condition; each subscript is out of range (fatal); the statement's own operation
meets its condition (size error, overflow, a missing program, at end, invalid key, a failed OPEN or CLOSE). The handlers are none, checking not
enabled, a USE procedure that completes normally, that executes RESUME AT NEXT STATEMENT or RESUME AT a procedure-name, and at
2023 a WHEN phrase. A fatal condition that ends the run unit is a run of its own, one for each form.

The rules it applies beyond the general one: CALL and INVOKE activate nothing when a condition exists in an argument (§2023:14.9.4.4 GR3a,
§2023:14.9.23.4 GR7a); a function or an inline method invocation whose argument meets a condition is not activated, and the statement is left (§2023:8.4.3.2.4 GR6a,
determination D-FUNCTION-NOT-ACTIVATED), whether a function in the argument raised the condition or the argument's own content did (EC-DATA-CONVERSION, a condition of the
statement's operation in the matrix); a report entry whose PRESENT WHEN condition has no value is absent and a SUM addend without one adds nothing (§2023:14.9.16.4 GR8,
§2023:13.18.54.4 GR9); ALLOCATE evaluates the number of characters before its RETURNING item (§2023:14.6.4 GR7); the checking of a condition a SOURCE
clause's operand raises is the GENERATE or TERMINATE statement's (§2023:7.3.25.4 GR6); RESUME AT NEXT STATEMENT in a procedure of a SORT leaves the SORT
(§2023:14.9.40.4 GR17).

Results the text leaves open are declared with the form and not asserted: a condition-name series of SET when a member is left; the output
of WRITE, REWRITE and RELEASE FROM when the implicit MOVE is left; an arithmetic statement with a SIZE ERROR phrase when nothing
takes the condition; CALL, INVOKE and the activation of a function when checking is not enabled; whether the arguments after the interrupted one are evaluated;
RESUME AT NEXT STATEMENT and a WHEN phrase in a GENERATE or TERMINATE; whether a report item is presented whose operand's outermost function met the condition; a FREE operand interrupted with no handler at 2023.

Two of its expectations are about the order of identification and rest on readings of this document:

- The range check of a subscript belongs to the subscript step of §2023:14.6.4. In `UNSTRING U DELIMITED BY "," INTO X(TR(1))
  X(TR(2)) X(TR(3)) ...` with the second subscript out of range, two functions run and nothing is transferred
  (§2023:8.4.2.3.4 GR2, §2023:14.6.13.1.3). The binder makes the test there (`OperandIdentification.Test`).
- An arithmetic statement's initial evaluation is complete before a receiver is identified. In `COMPUTE A B(TR(2)) = 100 / Z`
  with Z zero, the receiver is never accessed, so its function does not run (§2023:14.7.7 rule 4, §2014:14.7.6, §2002:14.6.6).
  `ArithmeticEmitter` keeps that order.

## 6. Alternatives

### 6.1 The full model

Every statement is a program in a small step language (identify, evaluate, store, operate, branch, repeat), and the
emitters of the statement kinds are replaced by one interpreter of that language over the emit tree. Everything
about interruption then follows from the step list.

Rejected. UNSTRING, INSPECT, SEARCH, SORT, PERFORM VARYING, EVALUATE and the report writer need loops, data-dependent
branches and calls into run-time procedures; a step language that can say them is a second intermediate language beside
the emit tree, and the verb emitters (which are where numeric stores, moves and input-output are made fast and
idiomatic) would be rewritten into it. A run-time raise is also thrown from inside a run-time body, which no step list
sees.

### 6.2 A step list on every bound statement

Each `BoundStatement` carries its phrases, its completion rule and its ordered steps as a required member. The guard, the
NOT gate, the status stores and the identification code are generated from it, and the matrix reads its expectations from
the same list.

Not built. The step lists are in the test project, one for each form. The orders that the hand-written code has to keep can be
stated by the binder's identification step itself: the bounds tests by `OperandIdentification.Test`, ALLOCATE's order by
`OperandOrder.Sequence`. What the required member would add is that a statement kind without a step list does not build
(section 3.2, the fifth item).

### 6.3 Expected values written by hand

Rejected for the matrix. The forms, times their points and handlers, times three editions, are thousands of
expectations that would be copied from output and then trusted. Each is computed instead from the form's step list, in which each
identification carries the rule that places it.

## 7. The disposition and the editions

### 7.2 The disposition (layer: run time)

`ExceptionEngine.NonfatalOutcome` is the one rule. `selected` is the selection's `DispatchResult`; the answer is a
`DispatchResult`: `ResumeNext` when the statement is left, `NoValue` when the operand being evaluated has no value,
`selected` when the statement goes on. In order:

1. A RESUME AT procedure-name is a transfer and stands.
2. RESUME AT NEXT STATEMENT leaves the statement, unless the condition's rule lets the operation continue after it.
3. A handled condition is counted, for the NOT phrase, at every edition.
4. While the statement's identification or an argument's evaluation is one that a condition ends, the answer is `NoValue`, whether
   a procedure ran or none qualified, unless the condition's rule lets the operation continue. §2023:14.7.5 p2 names no
   handler (determination D-SIZE-ERROR-IN-IDENTIFICATION).
5. With no handler the statement goes on. After a procedure it goes on when the condition's rule, the statement's rule or the
   edition says so (§2023:14.9.49.4 GR13a against item 2 of the 2002 and 2014 text), and is left otherwise.

Its inputs:

| Input | Carried by |
|---|---|
| the condition's own rule | the enum `AfterProcedure`, a column of the catalog (`EcInfo.After`) |
| the statement's own rule | `NonfatalGoesOnChecking`, set by the guard of a GENERATE, TERMINATE or VALIDATE |
| the phase | `IdentificationEndsStatement`, which `OperandIdentificationPhase` turns off while an arithmetic statement operates if EC-DATA-CONVERSION is checked at it, and `ArgumentDepth` |
| the handler's answer | `selected` |
| the edition | `DialectBehavior.NonfatalProcedureLeavesTheStatement` |

Callers: `RaiseIfEnabled` (the run time's raises), and `NonfatalOutcomeOf` and `ArgumentOutcomeOf` (emitted raises). Each throws
`RaiseResumeSignal` or lets the landing transfer when the answer is not "goes on".

- An implicit change past the expected capacity while an arithmetic statement with a SIZE ERROR phrase identifies its
  operands goes on at 2014, and at 2023 the statement is left. The same split, with 2002 as 2014, holds for the content of an
  operand whose conversion fails while the statement operates.
- `HandledWarning` is a separate entry: a successful input-output statement has nothing left to leave. It calls the
  same `NoteHandledNonfatal`.

### 7.5 Editions

An edition changes three things: the disposition (`NonfatalProcedureLeavesTheStatement`, read inside `NonfatalOutcome`; whether a
condition ends an arithmetic statement's identification, `SizeErrorPhraseExcludesItemIdentification`, which 1985 does not have; and
`FatalExceptionEndsDeclarativeAbnormally`, in the declarative-completion rule), the conditions and handlers that exist (the
catalog and the grammar), and what SORT and MERGE do with a condition of their own
(`SortMergeStatementDisposesItsFatalConditions`, `MergeTerminatesOnUnhandledNonfatalTransfer`). Each is a `DialectBehavior`
member.

## 8. The hard statements, worked

Steps are written `I(x)` identify, `S(x)` store, `Op` the operation, `St` status, `Each[...]` repeated.

### 8.1 COMPUTE with several receivers and SIZE ERROR

`COMPUTE A B(F(2)) C = F(1) + 4 ON SIZE ERROR ... NOT ON SIZE ERROR ...`

Steps: `I(F(1))`, `Op(evaluate)`, `Each[ I(receiver) S(receiver) ]`. A condition raised during an `I` ends the statement; one
raised during `Op` or `S` does not.

- F(1) raises a nonfatal condition, handled: ceases at every edition; nothing stored, neither phrase.
- The division in `Op` is by zero: no receiver is identified (`I(B(F(2)))` belongs to `Each`), no store,
  the SIZE ERROR phrase, no WHEN and no declarative.
- F(2) raises after A is stored: A keeps its value, the statement ceases, C is not stored, neither phrase runs.
- A overflows, C fits: A unchanged, C stored, then the phrase.

The matrix computes each expected trace by cutting the step list at the interruption.

### 8.2 UNSTRING

`UNSTRING U DELIMITED BY D(F(1)) INTO X(F(2)) DELIMITER IN Y(F(3)) COUNT IN N(F(4)) X(F(5)) WITH POINTER P TALLYING T`

Steps: `I(U) I(D) I(X1) I(Y1) I(N1) I(X2) I(P) I(T)`, then `Each[ S(X) S(Y) S(N) ]`, `S(P) S(T)`. Every `I` is at
the start of the statement: no rule of its own was found. Each `I` is complete, the
range check of its subscripts included, so the check of `I(X2)` is in the first eight steps and no `S` precedes it.

### 8.3 CALL with ON EXCEPTION and an argument that raises

`CALL "P" USING BY CONTENT E(F(1)) BY REFERENCE B(F(2)) ON EXCEPTION ... NOT ON EXCEPTION ...`

Steps: `I(E) I(B)`, `Op(activate)`.
The ON EXCEPTION phrase takes the activation's own conditions (EC-PROGRAM-NOT-FOUND and its siblings) and not the
arguments'. F(2) raises a nonfatal condition: P is not called at any edition, handled or not, and both phrases are skipped
(§2023:14.9.4.4 GR3a, §2014:14.9.4.3 GR3a, §2002:14.8.4.3 GR3a). A condition P propagates is raised in `Op`: the applicable statement is the
CALL (§2023:14.9.33.4 GR2).

### 8.4 READ INTO with INVALID KEY and a USE procedure

Steps: `I(key)`, `Op(read)`, `St(F)`, `I(into)`, `S(into)`: the INTO item is identified after the operation.

- Status 23: `St` precedes everything; INVALID KEY takes the condition and no USE procedure runs (§2023:9.1.13.1).
- No phrase for the status raised: the USE procedure sees the status; afterwards the statement is left at every edition
  (GR12 or GR7 of each USE statement).
- The INTO identifier raises a nonfatal condition: the record is read and the status is 00 in the procedure;
  at 2023 the move and NOT INVALID KEY do not happen; at 2002 and 2014 the move happens and the NOT phrase is skipped.

### 8.5 SET of a capacity

`SET CAPACITY OF T TO N`. Steps: `I(N)`, `S(capacity)`. The condition EC-BOUND-SET has
`AfterProcedure.GoesOnEitherWay`: the statement says nothing special, the catalog row does, and `NonfatalOutcome` reads it.
The order "raised before the change, the change survives" is inside one run-time body.

### 8.6 SORT with a declarative during its procedures

The sort itself (input procedure, sort, output procedure, implicit OPEN, READ, WRITE, CLOSE, §2023:14.9.40) is one step.
The statements inside the procedures are statements of their own; at 2023 a nonfatal condition in a RELEASE
leaves that RELEASE and the SORT goes on. What a fatal condition or a declarative that does not complete
normally does to the SORT is the SORT's own rule (§2023:14.6.13.1.3 item 2), from 2023
(`DialectBehavior.SortMergeStatementDisposesItsFatalConditions`).

### 8.7 PERFORM VARYING

`PERFORM VARYING A FROM F(1) BY F(2) UNTIL A > F(3) ... END-PERFORM`. Steps: `I(F(1)) I(A) S(A)`, then
`Each[ I(condition operands) ; body ; I(F(2)) I(A) S(A) ]`, every `I` at each use. At 2023 an interruption in the k-th test
leaves the PERFORM with A as the last augment set it (a condition in the BY operand after one
iteration leaves A at 1). At 2002 and 2014 the loop goes on and the procedure runs again at each test. The
body's statements are not steps of the PERFORM.

### 8.8 An inline PERFORM with WHEN handlers

The PERFORM itself has no operands. Its WHEN phrases are handlers, selected by the
rules of the USE statement (§2023:14.9.28.4 GR17), and the statement that is left is the lowest-level statement of
imperative-statement-1 in which the condition was raised. So the steps that matter are that inner statement's, and
`NonfatalOutcome` gives the same answer for a WHEN phrase as for a USE procedure. After a fatal
condition the WHEN statement runs and the run unit ends; FINALLY is not executed.

## 12. What the matrix and this document do not cover

- 1985: no clause was read for this document. COBOL-85 has no checking to turn on; its USE AFTER ERROR procedures, AT
  END, INVALID KEY, SIZE ERROR, OVERFLOW and ON EXCEPTION phrases have no cells.
- 2002 and 2014 cells marked "not checked" in section 2.
- Forms the matrix does not have: VALIDATE, screen ACCEPT and DISPLAY, SEND, RECEIVE, propagation across a CALL, exception objects,
  GLOBAL declaratives, EC-BOUND-OVERFLOW, indexed files.
- Positions that accept no identifier with a function or a subscript (a file-name, a procedure-name) have no cell.
- A step list is written by a person from the text. A wrong list fails against a right compiler, which is noticed, or agrees
  with a compiler that is wrong in the same way, which is not. Each identification step carries its citation, so that a reviewer can
  check it against one sentence.
- Not adjudicated: with EC-SIZE checked and no phrase, `COMPUTE A C3 = 100` with a one-digit A stores C3 and then runs the
  fatal procedure for A (§2023:14.7.7 rule 4 b against §2023:14.6.13.1.3); a WRITE whose FROM identifier raises has not set
  the FILE STATUS item when the procedure runs.
