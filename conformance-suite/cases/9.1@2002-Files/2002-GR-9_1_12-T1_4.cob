      *>--- conformance-case
      *> id: 2002-GR-9_1_12-T1_4
      *> rules: [2002-GR-9.1.12-T1.4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12 Table 1 row 4 (Files). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOGERR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LOGERRF"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 EX-NAME PIC X(31).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       D1-P.
           MOVE FUNCTION EXCEPTION-STATUS TO EX-NAME.
           IF EX-NAME = "EC-I-O-LOGIC-ERROR"
               DISPLAY "DECL LOGIC " FS(1:1)
           ELSE
               DISPLAY "DECL OTHER " FS(1:1)
           END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           READ F1.
           DISPLAY "AFTER " FS(1:1).
           STOP RUN.
