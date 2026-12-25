      *>--- conformance-case
      *> id: 2014-SR-13_18_22_2-3-legal
      *> rules: [2014-SR-13.18.22.2-3, 2002-SR-13.16.20.2-3,
      *>    SR-13.18.22.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.18.22.2 SR3 (EXTERNAL clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(3) IS EXTERNAL AS N"ABC".
       PROCEDURE DIVISION.
           MOVE "abc" TO R
           DISPLAY R
           STOP RUN.
