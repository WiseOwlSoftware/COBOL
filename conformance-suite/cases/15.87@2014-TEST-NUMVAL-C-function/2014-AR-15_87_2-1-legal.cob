      *>--- conformance-case
      *> id: 2014-AR-15_87_2-1-legal
      *> rules: [2014-AR-15.87.2-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.87.2 AR1 (TEST-NUMVAL-C function). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r25 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A15872-1-CHARS-CONTROL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "$1.50".
       01 T PIC 9(3).
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE T = FUNCTION TEST-NUMVAL-C("C R1.50" "C R")
           MOVE T TO E
           DISPLAY "[" E "]"
           COMPUTE T = FUNCTION TEST-NUMVAL-C("U1.50" " U ")
           MOVE T TO E
           DISPLAY "[" E "]"
           STOP RUN.
