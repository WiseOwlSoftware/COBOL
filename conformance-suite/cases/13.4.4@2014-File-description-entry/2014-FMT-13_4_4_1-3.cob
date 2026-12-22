      *>--- conformance-case
      *> id: 2014-FMT-13_4_4_1-3
      *> rules: [2014-FMT-13.4.4.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.4.4.1 (File description entry). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF043.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "rf1.dat"
               ORGANIZATION IS RELATIVE
               FILE STATUS IS FS.
           SELECT F2 ASSIGN TO "rf2.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS K2
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1 EXTERNAL
           BLOCK 100.
       01 R1.
           05 K1 PIC X.
           05 A1 PIC XXX.
       FD F2 IS EXTERNAL AS "RFEXT2"
           BLOCK CONTAINS 100.
       01 R2.
           05 K2 PIC X.
           05 A2 PIC XXX.
       WORKING-STORAGE SECTION.
       01 FS PIC XX EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "1abc" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           MOVE SPACES TO R1
           READ F1
           DISPLAY FS " " R1
           CLOSE F1
           OPEN OUTPUT F2
           MOVE "1abc" TO R2
           WRITE R2
           CLOSE F2
           OPEN INPUT F2
           MOVE SPACES TO R2
           READ F2
           DISPLAY FS " " R2
           CLOSE F2
           STOP RUN.
