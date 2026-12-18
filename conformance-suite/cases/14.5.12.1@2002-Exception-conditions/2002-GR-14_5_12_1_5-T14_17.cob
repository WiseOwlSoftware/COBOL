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
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-FLOW-GLOBAL-EXIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "NOFILE.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 IS GLOBAL.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS  PIC XX IS GLOBAL.
       01  WS-CNT PIC 9 VALUE 0 IS GLOBAL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F1.
       D1-P.
           ADD 1 TO WS-CNT
           DISPLAY "DECL " WS-FS.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           CALL "INNERP"
           DISPLAY "BACK " WS-CNT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
       P1.
           READ F1
           DISPLAY "AFTER READ " WS-CNT
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
