      *>--- conformance-case
      *> id: 2002-RV-15_37-p2-2
      *> rules: [2002-RV-15.37-p2, 2014-RV-15.6-T22.37,
      *>    2014-RV-15.43-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.37 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(7).
       01 M PIC 9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION FACTORIAL
              (FUNCTION INTEGER-OF-DAY(1601003))
           DISPLAY R
           MOVE FUNCTION DAY-OF-INTEGER
              (FUNCTION INTEGER-OF-DAY(1601003)) TO R
           DISPLAY R
           STOP RUN.
