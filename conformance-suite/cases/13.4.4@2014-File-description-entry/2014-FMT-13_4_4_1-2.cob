      *>--- conformance-case
      *> id: 2014-FMT-13_4_4_1-2
      *> rules: [2014-FMT-13.4.4.1]
      *> accept: [2014]
      *> requires: [2014-A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.4.4.1 (File description entry). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF042.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "rf1.dat"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1 RECORD IS VARYING IN SIZE FROM 1 TO 60 CHARACTERS
           FORMAT NUMERIC BIT CHARACTER DATA.
       01 R1.
           05 RX PIC X(2).
           05 RN PIC 9(3).
           05 RB PIC 1(4) USAGE BIT.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 NM PIC X(12) VALUE "rfdyn.dat".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "ab" TO RX
           MOVE 12 TO RN
           MOVE B"1010" TO RB
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           MOVE SPACES TO RX
           MOVE 0 TO RN
           MOVE B"0000" TO RB
           READ F1
           DISPLAY FS " " RX " " RN(1:3) " " RB
           CLOSE F1
           STOP RUN.
