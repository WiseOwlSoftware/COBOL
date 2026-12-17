      *>--- conformance-case
      *> id: 2002-RV-15_6-T1_2
      *> rules: [2002-RV-15.6-T1.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.6 Table 1 row 2 (Intrinsic functions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 99.99.
       PROCEDURE DIVISION.
           COMPUTE W = FUNCTION NUMVAL("12.50") * 2
           DISPLAY W
           STOP RUN.
