      *>--- conformance-case
      *> id: 2002-RV-15_56_3-2-2
      *> rules: [2002-RV-15.56.3-2, 2014-RV-15.64.3-3]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:15.56.3 RV2 (NUMVAL-F function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NVFSTD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A  PIC 9V9(20).
       01  W-A-E PIC 9.9(20).
       PROCEDURE DIVISION.
           COMPUTE W-A = FUNCTION NUMVAL-F ("0.1E+0")
           MOVE W-A TO W-A-E
           DISPLAY W-A-E
           STOP RUN.
