# PB6883 addendum 2026-12-07 (finisher round 2): the review's R1-1, R1-2 and R1-4

## R1-1: a critical status is taken only by the USE procedure that applies to it

`critical_status.classify` compared a STOP's depth with 0 and let any later declarative take the status. Two non-portable shapes
were kept: p2.cob at 85 (inside FA's USE procedure, a CLOSE of FB gives 42 with no USE procedure for FB; the procedure DISPLAYs and
STOPs RUN at depth 1) and p1.cob at 2023 (an OPEN's 35 with no USE procedure; the program goes on and a later EC-SIZE declarative
RESUMEs). What follows a critical status that no applicable USE procedure takes is the implementor's (§1985:IX.1.3.4; §1985:C.2 item
43, "or if none applies, after completion of the normal input-output control system error processing").

**Mechanism.** The trace gains two events. `use <file> <depth>` is written when the generated I-O hook selects a USE procedure for
the file's status: `CobolFile.UseSelected`, emitted in every case `UseTierEmitter` renders (the file-name and open-mode tiers of
`__IoCheck`, `__IoCheckEc` and `__RunGlobalUse`) and before the EC-I-O tier in `__IoCheckEc`. `enter <depth>` is written when a
declarative starts (`ExceptionEngine.EnterDeclarative`). A critical status at depth d leaves an obligation. The next events must be
its file's `use` at d (a second `use` is allowed, for a later tier when the first ran nothing) and then `enter` at d + 1. After that,
only a STOP above d (`use-ends-run`) or a RESUME at d + 1 (`resume`) discharges it. A `leave` to d or less, another status at d or
less, an `end`, or a STOP at d or less is `continues`. A critical status inside the procedure is its own obligation, innermost
first. The reading's digest covers `classify` and its helper.

**Deliberate change to an existing must-keep shape.** "A USE procedure whose nested USE procedure returns, and which then ends the
run unit itself" was must-keep. It is now must-withdraw. The nested critical status's applicable USE procedure returned, and what
the run unit does after that is the implementor's (the same rule as p2), so the outer procedure's STOP RUN does not make it
portable. Every other must-keep shape is kept. New self-test cases: (a), (b), another file's USE procedure, a selected procedure not
executed, a RESUME in a nested declarative, and a RESUME that takes the nested status (kept).

**Proof.** Probes rebuilt on this tree, under the trace. p1 at 2023 reads `status 35 1 0, enter 1, resume 1, leave 0, stop 0, end 0`
and classifies as `continues` ("35 on p1-missing.dat, and no USE procedure applies to it"). p2 at 85 reads `... status 10 0 0, use
p2a 0, enter 1, status p2b 42 1 1, stop 1, leave 0, end 0` and classifies as `continues` ("42 on p2b.dat, and no USE procedure
applies to it"). `status_reads.py --edition E --record` was run for all four editions. The test counts and the verdict of every test
are unchanged: 85 960 (none 932, use-ends-run 28), 2002 113, 2014 49, 2023 59 (all none). Each recorded test's verdict was compared
before and after: 0 changed, 0 added, 0 gone. So none of the 28 use-ends-run tests at 85 relied on the hole.

## R1-2: the 2002 citation

PB6883.md cited §2002:9.1.13 (the invalid key condition) in spec_refs and item 4. It now cites §2002:9.1.12 p3, §2014:9.1.12 and
§2023:9.1.13.1, each `cite.py --check` OK on "The implementor may either continue or terminate the execution of the run unit". `git
grep "2002:9.1.13"` across docs, the harness and the PB6883 notes found no other site of this citation; the spec catalog's own §2002:9.1.13
rows are that clause.

## R1-4: one refusal per construct is the parse arm's rule

GROUP-USAGE NATIONAL GROUP-USAGE NATIONAL and ANY LENGTH ANY LENGTH at 85 each drew two COBOL0900. Round 1's RAISING fix was bespoke:
it moved the gate to the two statement visitors. It is generalised now. Every parse-arm gate goes through `ParseArm.Check`, which
reports a construct once per owner. The owner (`ParseArm.OwnerOf`) is the nearest rule node, the gated node included, whose rule is
a statement (`...Statement`) or an entry (`...Entry`). `CursorFollowingVisitor.Current` names the node being visited.
`VisitRaisingPhrase` is restored, the two statement-level copies are gone, and 1985-FMT-X.5.4.2 is as main has it. Two statements,
or two entries, are each refused once.

The sweep (a scratch script, not in the tree: the parse-arm visitors that call a gate, against grammar rules reachable from a `*`/`+` repetition
directly or through an all-alternatives wrapper such as `dataDescriptionClause`) lists 74 gated rules that can repeat. Each now
reports once per statement or entry it lies in; a gate in no statement or entry still reports each occurrence. The list covers the data description clauses (aligned, anyLength, based, constantRecord, dynamicLength,
external, format, global, groupUsage, occurs, picture, property, sameAs, selectWhen, type, typedef, usage, value), the file and
report clauses (codeSet, dataRecords, labelRecords, multipleFile, organization, padding, record, relativeKey, rerun, sharing, valueOf,
the report* clauses), the SPECIAL-NAMES and OPTIONS clauses, `repositoryEntry`, and the statement-internal phrases
(addressIdentifier, concatenationExpression, functionCall, initializeCategoryName, initializeReplacingItem,
inlineMethodInvocation, invokeArgument, negatedAbbreviatedRelation, nonReceivableIdentifier, openFileSpec, performVarying,
performVaryingAfter, subscriptPart, usingParameter). Tests at 85: `ChoiceIndicatorsEditionGateTests.ADataDescriptionClauseAt85_IsOneCobol0900PerEntry`
(GROUP-USAGE twice and ANY LENGTH twice give one COBOL0900 each, naming "requires COBOL-2002 (targeting COBOL-85) - the ... clause";
two entries give two), and `TheRaisingPhraseAt85_IsOneCobol0879NamingItsEdition` (unchanged, still green through the general rule).
The full Unit suite has 45,598 tests, all passing.
