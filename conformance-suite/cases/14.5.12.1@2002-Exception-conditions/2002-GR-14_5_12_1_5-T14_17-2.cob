      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_17-2
      *> rules: [2002-GR-14.5.12.1.5-T14.17, 2014-GR-14.6.12.1.5-T14.22]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 17 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN17.
       PROCEDURE DIVISION.
           CALL "SUB17"
           DISPLAY "BACK IN MAIN"
           STOP RUN.
       END PROGRAM MAIN17.
       >>TURN EC-FLOW-GLOBAL-EXIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB17.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "GLB17.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS  PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE GLOBAL AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       D1-P.
           DISPLAY "IN GLOBAL DECL"
           PERFORM D2-P.
       D2 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
       D2-P.
           DISPLAY "LEAVING"
           EXIT PROGRAM.
       D3 SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-GLOBAL-EXIT.
       D3-P.
           DISPLAY "CAUGHT GLOBAL-EXIT".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "START"
           READ F1
           DISPLAY "NOT REACHED"
           GOBACK.
       END PROGRAM SUB17.
