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
      *> requires. Placed from the audit's draft, confirmed by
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
           DISPLAY "SECOND " W.
       P2.
           DISPLAY "THIRD".
           STOP RUN.
       P3.
           DISPLAY "NOT REACHED".
