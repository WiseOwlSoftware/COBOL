*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb442_f3_when_io_enablement
*> rules: [GR-9.1.12-1, GR-14.9.28.4-17]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB442 - an I-O statement in a paragraph PERFORMed from an exception-checking PERFORM's
      *> imperative-statement-1: the WHEN phrase selects its condition exactly when the condition is
      *> RAISED there, and enablement is a property of the paragraph's own text (docs/CONFORMANCE.md §3
      *> D-F3S (c)).
      *>
      *> THE RULES, and every expected value below derived from them (no observation):
      *>  9.1.12 - "When execution of an input-output statement raises an exception condition", item 1
      *>    selects a WHEN phrase "of an active PERFORM statement" before item 2's USE declaratives.
      *>  9.1.13.1 - "Whether or not the exception condition is raised depends on whether or not checking
      *>    for that exception condition is enabled"; 7.3.25.4 GR6 - a TURN enables checking for the
      *>    statements "that follow in the compilation group"; 14.9.28.4 GR14's implicit TURN is written
      *>    before imperative-statement-1's first statement, so it covers the PERFORM's own text only.
      *>  Q1: RD-A precedes the >>TURN below, so its READ past end of file raises nothing; the at-end
      *>    status 10 is an unsuccessful completion, and 14.9.49.4 GR6 runs the USE procedure for F (no
      *>    exception condition, so none matched a WHEN): DECL-F 10, then RD-A continues.
      *>  Q2: RD-B follows the >>TURN, so its READ raises EC-I-O-AT-END while the PERFORM is active; the
      *>    WHEN EXCEPTION F phrase selects it and the USE declarative is ignored (14.9.28.4 GR17), and the
      *>    nonfatal condition continues after the READ (GR20): Q2-WHEN, then RD-B continues.
      *>
      *> WHY EACH LEG CAN FAIL: Q1 fails if the PERFORM's implicit TURN leaked into text outside it; Q2
      *> fails if the WHEN reached only statements written inside the PERFORM.
      *>
      *> EDITIONS: 2023 only - the exception-checking PERFORM is a 2023 facility; the edition gate is
      *> negative/pb441-f3-perform-below-2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB442IOEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb442ioen.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS F-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-F SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D-F-P.
           DISPLAY "DECL-F " F-ST.
       END DECLARATIVES.
       MAIN SECTION.
       M-SEED.
           OPEN OUTPUT F
           CLOSE F.
       M-Q1.
           OPEN INPUT F
           PERFORM
               PERFORM RD-A
               DISPLAY "Q1-AFTER"
           WHEN EXCEPTION F
               DISPLAY "Q1-WHEN " F-ST
           END-PERFORM
           CLOSE F.
       M-Q2.
           OPEN INPUT F
           PERFORM
               PERFORM RD-B
               DISPLAY "Q2-AFTER"
           WHEN EXCEPTION F
               DISPLAY "Q2-WHEN " F-ST
           END-PERFORM
           CLOSE F
           STOP RUN.
       RD-A.
           READ F
           DISPLAY "RD-A-AFTER".
       >>TURN EC-I-O CHECKING ON
       RD-B.
           READ F
           DISPLAY "RD-B-AFTER".
*>--- test
*> id: pb442_f3_when_method_scope
*> rules: [GR-9.1.12-1, GR-14.9.28.4-17]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB442 - an exception-checking PERFORM's WHEN phrase never selects a condition raised in
      *> a METHOD it INVOKEs, whatever the method contains (docs/CONFORMANCE.md §3 D-F3S).
      *>
      *> THE RULES, and the expected values derived from them (no observation):
      *>  14.6.13.1.1 - an exception status indicator "exists for each function, method, or program": the
      *>    READ past end of file in method RDR raises EC-I-O-AT-END (checking is enabled by the >>TURN
      *>    written before the class) in the METHOD's runtime element. 14.6.13.1.4 then applies there:
      *>    no conditional phrase, no exception-checking PERFORM of the method's own is executing, no USE
      *>    statement, so 4) execution continues - RDR-AFTER with the at-end status 10 (9.1.13).
      *>  14.9.18.4 GR1 b) - a condition reaches the activator only when it is propagated (RAISING); RDR
      *>    propagates nothing, so the driver's WHEN EC-I-O-AT-END never runs and imperative-statement-1
      *>    completes: DRV-AFTER, then DRV-DONE.
      *>
      *> WHY THE LEG CAN FAIL: before kb/Work PB442 a method of a class that holds an exception-checking
      *> PERFORM (OTHER3) consulted the run unit's whole frame stack at an I-O raise and ran the DRIVER's
      *> WHEN inside the method (DRV-WHEN-LEAK, then the method went on).
      *>
      *> EDITIONS: 2023 only - the exception-checking PERFORM is a 2023 facility; the edition gate is
      *> negative/pb441-f3-perform-below-2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB442MDRV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB442MCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB442MCLS.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB442MCLS "NEW" RETURNING O
           PERFORM
               INVOKE O "RDR"
               DISPLAY "DRV-AFTER"
           WHEN EC-I-O-AT-END
               DISPLAY "DRV-WHEN-LEAK"
           END-PERFORM
           DISPLAY "DRV-DONE"
           STOP RUN.
       END PROGRAM PB442MDRV.
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. PB442MCLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb442mio.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS F-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       PROCEDURE DIVISION.
       METHOD-ID. RDR.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY "RDR-AFTER " F-ST
           CLOSE F.
       END METHOD RDR.
       METHOD-ID. OTHER3.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM
               DISPLAY "OTHER3"
           WHEN EC-SIZE-OVERFLOW
               DISPLAY "OTHER3-WHEN"
           END-PERFORM.
       END METHOD OTHER3.
       END OBJECT.
       END CLASS PB442MCLS.
*>--- test
*> id: pb344_use_f3_perform_preempt
*> rules: [GR-9.1.12-1, GR-9.1.12-2, GR-14.9.49.4-6]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB344 — the ISO edition the compilation targets reaches the file connectors and the
      *> generated USE-declarative selector.  Until PB344 no edition reached either, so the 2023 rules
      *> were served to --std 85, 2002 and 2014 as well.
      *>
      *> THE RULES, and every expected value below derived from them (no observation):
      *>  14.9.49.4 GR6's leading clause — "If the input-output statement that raised the exception was
      *>    specified in imperative-statement-1 of an exception-checking PERFORM statement and the exception
      *>    condition did not match the criteria in any WHEN phrase" — the USE declarative is selected only on
      *>    the NO-MATCH side.  Q1 is the match side (the WHEN runs, the declarative does not); Q2 is the
      *>    no-match side (the declarative runs).
      *>  14.9.30.4 GR24 a) — the at end condition sets '10' and raises EC-I-O-AT-END (9.1.13.1).
      *>  14.9.33.4 GR2 — RESUME NEXT STATEMENT continues with the statement following the raising one, which
      *>    is why Q1-AFTER follows Q1-WHEN.
      *>
      *> EDITIONS: 2023 only — the exception-checking PERFORM is a 2023 facility (Annex E.2 item 19 b) calls
      *> the READ half of this change "part of the inline-exception-checking PERFORM enhancement"), so this
      *> program has no earlier-edition copy.  kb/Work PB344 closes GR-14.9.49.4-6's untested half with it.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB344F23.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb344f23.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS F-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-IN SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D-IN-P.
           DISPLAY "DECL-IN".
       END DECLARATIVES.
       MAIN SECTION.
       M-SEED.
           OPEN OUTPUT F
           WRITE F-REC FROM "AAAA"
           CLOSE F.
       M-Q1.
      *> Q1 — a WHEN phrase matches the raised EC-I-O-AT-END: it preempts and IGNORES the declarative.
           OPEN INPUT F
           PERFORM
               READ F
               READ F
               DISPLAY "Q1-AFTER"
           WHEN EC-I-O-AT-END
               DISPLAY "Q1-WHEN"
               RESUME NEXT STATEMENT
           END-PERFORM
           CLOSE F.
       M-Q2.
      *> Q2 — no WHEN phrase matches: the USE declarative tiers are selected instead.
           OPEN INPUT F
           PERFORM
               READ F
               READ F
               DISPLAY "Q2-AFTER"
           WHEN EC-SIZE-OVERFLOW
               DISPLAY "Q2-WHEN"
               RESUME NEXT STATEMENT
           END-PERFORM
           CLOSE F
           STOP RUN.
