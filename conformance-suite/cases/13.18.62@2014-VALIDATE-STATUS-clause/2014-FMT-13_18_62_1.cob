      *>--- conformance-case
      *> id: 2014-FMT-13_18_62_1
      *> rules: [2014-FMT-13.18.62.1]
      *> accept: [2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.62.1 (VALIDATE-STATUS clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r38 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC X VALUE "A".
          05 B PIC X VALUE "B".
       01 E1 PIC X VALUE "E".
       01 S PIC X VALIDATE-STATUS "E" WHEN NO ERROR
           FOR A B.
       PROCEDURE DIVISION.
       M.
           VALIDATE R.
           DISPLAY "OK".
           STOP RUN.
