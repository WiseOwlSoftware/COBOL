      *>--- conformance-case
      *> id: 2002-RV-15_30-p1
      *> rules: [2002-RV-15.30-p1, 2014-RV-15.32-p1, 2014-RV-15.32-p2,
      *>    2002-RV-15.30-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.30 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPTEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-INT    PIC 9(4).
       01 W-FRAC   PIC 9V99.
       01 W-EDIT   PIC 9.99.
       01  W-INT-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE W-INT ROUNDED = FUNCTION EXP10(3)
           MOVE W-INT TO W-INT-E
           DISPLAY W-INT-E
           COMPUTE W-INT ROUNDED = FUNCTION EXP10(0)
           MOVE W-INT TO W-INT-E
           DISPLAY W-INT-E
           COMPUTE W-FRAC ROUNDED = FUNCTION EXP10(-2)
           MOVE W-FRAC TO W-EDIT
           DISPLAY W-EDIT
           STOP RUN.
