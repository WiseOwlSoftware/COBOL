- **D-NONFATAL-PROCEDURE-COMPLETION — where execution goes on after the procedure of a nonfatal exception condition, and the
  interrupted statement's NOT phrase (§2023:14.6.13.1.4 2) and 3), §2023:14.9.49.4 GR13 a), §2023:14.9.28.4 GR20; §2014:14.6.12.1.3
  2); §2002:14.5.12.1.3 2)).** The three texts say of a USE procedure that completes normally:
  - **COBOL 2002 and COBOL 2014**: "execution continues as specified in the statement for normal execution." Neither edition's USE statement
    says more of a condition that is not an EC-I-O one. **The interrupted statement finishes**: a COMPUTE stores the value it had begun to
    evaluate, a STRING transfers, an IF chooses its branch.
  - **COBOL 2023**: "execution continues as specified in the rules for normal execution." The rule for it is the USE statement's: "If the
    exception condition is not fatal, control is returned to an implicit CONTINUE statement following the statement whose execution caused
    the exception" (§2023:14.9.49.4 GR13 a)). A WHEN phrase has the same rule: "execution continues with an implicit CONTINUE statement
    immediately following the statement in imperative-statement-1 in which the exception condition occurred" (§2023:14.9.28.4 GR20).
    **The interrupted statement is left where the condition arose**: what it had not yet done is not done. That holds for a condition of the
    statement's own operation, for one of an operand it evaluates, and for one a function or an inline method invocation of the statement
    propagates, which belongs to the statement that holds the reference (§2023:14.9.33.4 GR2 a) 2.).

  **The conditions and statements that go on at 2023**, because a rule of their own says what follows:
  - EC-RANGE-INVALID: "upon completion of any exception processing, execution proceeds as if the range of values were empty" (§2023:14.7.8 GR2).
  - EC-BOUND-OVERFLOW, after RESUME NEXT STATEMENT alone: the operation is "allowed to continue" when checking is off or the procedure
    "executes a RESUME statement with the NEXT STATEMENT phrase" (§2023:8.5.1.9.6 GR1). After a procedure that completes normally the
    capacity is not changed and the statement is left.
  - Any nonfatal condition of a VALIDATE statement: "execution continues as if the exception condition had not been set to exist" (§2023:14.9.50.4 GR6).
  - Any nonfatal condition of a GENERATE or TERMINATE statement: "execution resumes at the next report item, line, or report group"
    (§2023:14.9.16.4 GR8, §2023:14.9.46.4 GR5).
  - A FREE statement of several operands: "processing resumes at the next implicit FREE statement, if any" (§2023:14.9.15.4 GR2).
  - EC-BOUND-SET, the EC-STORAGE-NOT-AVAIL of SET SIZE, and EC-REPORT-NOT-TERMINATED: the rule that sets the condition also states the whole
    result of the operation (the new capacity, §2023:14.9.39.4 GR30; the length 0 or the maximum, §2023:14.9.39.4 GR37 and GR38; "the CLOSE
    statement for that file is completed", §2023:14.9.6.4 GR5), so that result stands and the statement has nothing left to do.
  - A nonfatal input-output condition: control goes "to an implicit CONTINUE statement following the input-output statement"
    (§2023:14.9.49.4 GR7 b) and GR12 b)), whose operation is complete (D-READ-INTO-WARNING).

  **The NOT phrase is not executed, in every edition.** "If a conditional phrase with a NOT phrase is specified in the interrupted statement,
  the imperative-statement in that phrase is not executed": NOT ON SIZE ERROR, NOT ON OVERFLOW, NOT ON EXCEPTION, NOT AT END, NOT INVALID KEY
  and NOT AT END-OF-PAGE. The condition need not be the phrase's own: a condition of an operand interrupts the statement as well. A
  condition that no procedure took leaves the phrase to the statement's rules (the last item of the same list); for a CALL those are
  D-PROPAGATED-NOT-ON-EXCEPTION. A condition handled inside an activated element is not one of the activating statement's.

  **An exception object is not one of these conditions** (the list begins "If a nonfatal exception condition other than an exception object
  is set to exist"). For one that an EXIT or GOBACK statement raised, every edition says "execution continues as specified in the activating
  statement for normal execution" (item 2) of the second list of §2023:14.6.13.1.5, §2014:14.6.12.1.4 and §2002:14.5.12.1.4) and nothing of
  the NOT phrase, and §2023:14.9.49.4 GR13 is a rule of the USE statement's exception-name format: the activating statement finishes, its
  NOT phrase with it. <!-- maintainers: Witnesses:
  `conformance:cases/14.6.13.1.4-Nonfatal-exception-conditions/nonfatal_use_procedure_ends_the_statement` (2023),
  `conformance:cases/14.6.12.1.3@2014-Non-fatal-exception-conditions/nonfatal_use_procedure_statement_finishes` (2002 and 2014),
  `conformance:cases/14.6.13.1.4-Nonfatal-exception-conditions/nonfatal_condition_skips_every_not_phrase`,
  `conformance:cases/14.6.13.1.4-Nonfatal-exception-conditions/table_overflow_skips_the_not_phrase` and `conversion_skips_the_not_phrase` (same
  directory; the run time raises the condition),
  `conformance:cases/14.6.13.1.5-Exception-objects/object_procedure_statement_finishes`,
  `conformance:cases/14.9.28-PERFORM/f3_when_nonfatal_abandons_the_statement`,
  `conformance:cases/14.9.49-USE/pb367b_nonfatal_runtime_dispatch`. -->
