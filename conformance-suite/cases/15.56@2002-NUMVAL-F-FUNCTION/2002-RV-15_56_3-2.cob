      *>--- conformance-case
      *> id: 2002-RV-15_56_3-2
      *> rules: [2002-RV-15.56.3-2, 2014-RV-15.64.3-3]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:15.56.3 RV2 (NUMVAL-F function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NVFTEST.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A  PIC 9(4).
       01  W-B  PIC -9.99.
       01  W-C  PIC 9(3).9(3).
       01  W-A-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE W-A = FUNCTION NUMVAL-F ("1.5E+2")
           MOVE W-A TO W-A-E
           DISPLAY W-A-E
           COMPUTE W-B = FUNCTION NUMVAL-F (" -2.5E-1")
           DISPLAY W-B
           COMPUTE W-C = FUNCTION NUMVAL-F ("12.345E+0")
           DISPLAY W-C
           STOP RUN.
