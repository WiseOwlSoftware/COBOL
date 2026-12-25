      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_10
      *> rules: [2002-RV-15.5-T22.10, 2014-RV-15.6-T22.11,
      *>    2014-AR-15.17.2-1, 2014-RV-15.17.3-1, 2002-RV-15.15.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.5 Table 22 row 10 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COSTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC -9.999.
       PROCEDURE DIVISION.
           COMPUTE E ROUNDED = FUNCTION COS(0)
           DISPLAY E
           COMPUTE E ROUNDED = FUNCTION COS(FUNCTION PI)
           DISPLAY E
           COMPUTE E ROUNDED = FUNCTION COS(FUNCTION PI / 3)
           DISPLAY E
           STOP RUN.
