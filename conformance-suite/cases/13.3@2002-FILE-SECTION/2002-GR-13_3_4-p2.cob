      *>--- conformance-case
      *> id: 2002-GR-13_3_4-p2
      *> rules: [2002-GR-13.3.4-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.3.4 p2 (File section). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FDTEST.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F1 IS GLOBAL.
       01 F1-REC PIC X(10).
       PROCEDURE DIVISION.
           CALL "INNERP"
           OPEN INPUT F1
           READ F1
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY F1-REC
           CLOSE F1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "GLOBALREC1" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
