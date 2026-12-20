      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_70
      *> rules: [2002-RV-15.5-T22.70]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 70 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TNV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       01  R-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION TEST-NUMVAL(" 123")
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = FUNCTION TEST-NUMVAL("1X3")
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
