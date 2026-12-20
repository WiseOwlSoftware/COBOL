      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_71
      *> rules: [2002-RV-15.5-T22.71]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 71 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TNVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 99.
       01  R-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION TEST-NUMVAL-C("1234.56") TO R
           MOVE R TO R-E
           DISPLAY R-E
           MOVE FUNCTION TEST-NUMVAL-C("12X4") TO R
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
