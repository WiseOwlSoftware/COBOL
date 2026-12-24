      *>--- conformance-case
      *> id: 2014-FMT-12_4_4_1
      *> rules: [2014-FMT-12.4.4.1, 2014-FMT-12.4.4.8.1,
      *>    2014-FMT-12.4.4.9.1]
      *> accept: [2014]
      *> requires: [2014-A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.1 (File control entry). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF026.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN "rf1.dat"
               ACCESS MODE IS SEQUENTIAL
               ALTERNATE RECORD IS A1
               STATUS FS
               LOCK MODE MANUAL LOCK ON RECORDS
               ORGANIZATION INDEXED
               RECORD IS K1
               SHARING ALL.
           SELECT F2 ASSIGN TO "x" USING NM
               STATUS FS
               LOCK IS AUTOMATIC
               INDEXED
               RECORD K2
               SHARING NO.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1.
           05 K1 PIC X.
           05 A1 PIC XXX.
       FD F2.
       01 R2.
           05 K2 PIC X.
           05 A2 PIC XXX.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 NM PIC X(12) VALUE "rfdyn.dat".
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
