      *>--- conformance-case
      *> id: 2002-RV-15_32_3-1
      *> rules: [2002-RV-15.32.3-1, 2014-RV-15.38.3-1, 2014-RV-15.38-p2,
      *>    2002-RV-15.32-p2, RV-15.42.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:15.32.3 RV1 (FRACTION-PART function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FRACTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9V9 VALUE +1.5.
       01 B PIC S9V9 VALUE -1.5.
       01 R PIC +9.9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION FRACTION-PART(A)
           DISPLAY R
           COMPUTE R = FUNCTION FRACTION-PART(B)
           DISPLAY R
           STOP RUN.
