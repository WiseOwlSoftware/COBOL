      *>--- conformance-case
      *> id: 2014-SR-13_18_45_2-11
      *> rules: [2014-SR-13.18.45.2-11]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.45.2 SR11 (RENAMES clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R11EQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 G.
             10 A PIC X(2) VALUE "ab".
             10 B PIC X(2) VALUE "cd".
          05 C PIC X(2) VALUE "ef".
       66 X1 RENAMES A THRU G.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "[" X1 "]".
           STOP RUN.
