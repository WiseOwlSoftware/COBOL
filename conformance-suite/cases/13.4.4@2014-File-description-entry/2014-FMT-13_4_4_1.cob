      *>--- conformance-case
      *> id: 2014-FMT-13_4_4_1
      *> rules: [2014-FMT-13.4.4.1, 2014-SR-13.4.4.2-4]
      *> accept: [2014]
      *> requires: [2014-A.3-21]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.4.4.1 (File description entry). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF041.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL-A IS NATIVE
           ALPHABET AL-N FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "rf1.dat"
               FILE STATUS IS FS.
           SELECT F2 ASSIGN TO "rf2.dat"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1 CODE-SET FOR ALPHANUMERIC AL-A.
       01 R1 PIC X(4).
       FD F2 CODE-SET FOR NATIONAL AL-N.
       01 R2 PIC N(4).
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
           MOVE N"1abc" TO R2
           WRITE R2
           CLOSE F2
           OPEN INPUT F2
           MOVE SPACES TO R2
           READ F2
           DISPLAY FS " " R2
           CLOSE F2
           STOP RUN.
