      *>--- conformance-case
      *> id: 2002-GR-14_1_3-1
      *> rules: [2002-GR-14.1.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.3 GR1 (Procedure division structure). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Execution begins with the first statement of the
      *> procedure division, excluding declaratives. Statements are then
      *> executed in the order in which they are presented; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * EXECUTION ORDER TEST
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXECORD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "FDAT".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X.
       WORKING-STORAGE SECTION.
       01 W PIC 9 VALUE 1.
       01 E PIC Z.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D1P.
           DISPLAY "DECL".
       END DECLARATIVES.
       MAIN-S SECTION.
       P1.
           DISPLAY "FIRST".
           ADD 1 TO W.
           MOVE W TO E.
           DISPLAY "SECOND " E.
       P2.
           DISPLAY "THIRD".
           STOP RUN.
       P3.
           DISPLAY "NOT REACHED".
