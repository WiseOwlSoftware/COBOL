      *>--- conformance-case
      *> id: 2002-RV-15_59-p2-2
      *> rules: [2002-RV-15.59-p2, 2014-RV-15.6-T22.61,
      *>    2014-RV-15.67-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.59 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMNINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 999.
       01 N-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION FACTORIAL(FUNCTION ORD-MIN(3 9 4) + 2) TO N
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
