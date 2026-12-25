      *>--- conformance-case
      *> id: 2002-RV-15_50-p2
      *> rules: [2002-RV-15.50-p2, 2014-RV-15.57-p2, 2014-FMT-15.58.1,
      *>    2002-FMT-15.50.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.50 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-RES  PIC 9V9.
       01 W-OUT  PIC 9.9.
       PROCEDURE DIVISION.
           COMPUTE W-RES = FUNCTION MEAN (1 2)
           MOVE W-RES TO W-OUT
           DISPLAY W-OUT
           COMPUTE W-RES = FUNCTION MEDIAN (1 2)
           MOVE W-RES TO W-OUT
           DISPLAY W-OUT
           COMPUTE W-RES = FUNCTION MIDRANGE (1 2)
           MOVE W-RES TO W-OUT
           DISPLAY W-OUT
           COMPUTE W-RES = FUNCTION NUMVAL ("1.5")
           MOVE W-RES TO W-OUT
           DISPLAY W-OUT
           STOP RUN.
