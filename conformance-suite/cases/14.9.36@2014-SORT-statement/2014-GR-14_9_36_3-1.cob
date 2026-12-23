      *>--- conformance-case
      *> id: 2014-GR-14_9_36_3-1
      *> rules: [2014-GR-14.9.36.3-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.36.3 GR1 (SORT statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR1T.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT D ASSIGN TO "D.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD D.
       01 DR PIC X.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 4.
             10 K1 PIC X.
             10 K2 PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "11122122" TO T.
           SORT E DESCENDING KEY K1 K2.
           DISPLAY T.
           STOP RUN.
