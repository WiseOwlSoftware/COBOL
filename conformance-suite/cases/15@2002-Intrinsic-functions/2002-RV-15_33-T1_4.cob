      *>--- conformance-case
      *> id: 2002-RV-15_33-T1_4
      *> rules: [2002-RV-15.33-T1.4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.33 Table 1 row 4 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 99.
       01  X-E PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE X = FUNCTION MEAN(1 2 3) + 1
           MOVE X TO X-E
           DISPLAY X-E
           STOP RUN.
