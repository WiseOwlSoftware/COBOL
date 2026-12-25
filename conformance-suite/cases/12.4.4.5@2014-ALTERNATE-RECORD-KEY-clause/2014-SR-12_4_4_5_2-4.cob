      *>--- conformance-case
      *> id: 2014-SR-12_4_4_5_2-4
      *> rules: [2014-SR-12.4.4.5.2-4, 2014-FMT-12.4.4.5.1,
      *>    2002-SR-12.3.4.5.2-4, SR-12.4.5.6.3-4]
      *> accept: {from: 2002}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.5.2 SR4 (ALTERNATE RECORD KEY clause). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A4S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "a4s.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               ALTERNATE RECORD KEY IS AK SOURCE IS K B
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 K PIC X(3).
          05 B PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "001BBB" TO R
           WRITE R
           MOVE "002AAA" TO R
           WRITE R
           CLOSE F
           OPEN INPUT F
           MOVE "001" TO K
           MOVE "BBB" TO B
           READ F KEY IS AK
           DISPLAY "R=" FS " " R
           CLOSE F
           STOP RUN.
