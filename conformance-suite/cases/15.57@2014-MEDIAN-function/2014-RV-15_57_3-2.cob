      *>--- conformance-case
      *> id: 2014-RV-15_57_3-2
      *> rules: [2014-RV-15.57.3-2, 2014-RV-15.69.3-1]
      *> accept: [2014]
      *> requires: [2014-A.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.57.3 RV2; §2014:15.69.3 RV1 (MEDIAN function). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FEWARGS.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC -9(3).9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = FUNCTION MEAN (7).
           DISPLAY "MEAN1" R.
           COMPUTE R = FUNCTION MEAN (1 2 9).
           DISPLAY "MEAN3" R.
           COMPUTE R = FUNCTION PRESENT-VALUE (1, 8).
           DISPLAY "PV1" R.
           COMPUTE R = FUNCTION PRESENT-VALUE (1, 8, 4, 16).
           DISPLAY "PV3" R.
           COMPUTE R = FUNCTION MEDIAN (9 1 4 2).
           DISPLAY "MEDIAN4" R.
           COMPUTE R = FUNCTION MEDIAN (30 1 -5 2 7 100).
           DISPLAY "MEDIAN6" R.
           STOP RUN.
