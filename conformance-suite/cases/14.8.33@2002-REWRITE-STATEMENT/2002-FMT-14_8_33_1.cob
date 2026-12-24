      *>--- conformance-case
      *> id: 2002-FMT-14_8_33_1
      *> rules: [2002-FMT-14.8.33.1, 2014-FMT-14.9.33.1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-19, 2014-A.3-26, 2014-A.3-29, 2014-A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.1 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RWTEST.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-FS  PIC XX.
       01  WS-NEW PIC X(4) VALUE "XXXX".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "AAAA" TO R1
           WRITE R1
           MOVE "BBBB" TO R1
           WRITE R1
           CLOSE F1
           OPEN I-O F1
           READ F1
           REWRITE FILE F1 FROM WS-NEW
           END-REWRITE
           DISPLAY "S1:" WS-FS
           READ F1
           REWRITE R1 FROM "YYYY"
           END-REWRITE
           DISPLAY "S2:" WS-FS
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY "R1:" R1
           READ F1
           DISPLAY "R2:" R1
           CLOSE F1
           STOP RUN.
