      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_17
      *> rules: [2002-GR-14.5.12.1.5-T14.17]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 17 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: 14.8.13.2 SR2: EXIT PROGRAM shall not be specified
      *> in a declarative procedure whose USE statement has the GLOBAL
      *> phrase; the test's D1-P breaks this, so it need not compile; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "GEXIT.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 IS GLOBAL.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS  PIC XX IS GLOBAL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE GLOBAL AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       D1-P.
           DISPLAY "DECL " WS-FS.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1
           MOVE "ABC" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           READ F1
           CALL "INNERP"
           DISPLAY "BACK"
           CLOSE F1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "INNER"
           READ F1
           DISPLAY "AFTER READ"
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
