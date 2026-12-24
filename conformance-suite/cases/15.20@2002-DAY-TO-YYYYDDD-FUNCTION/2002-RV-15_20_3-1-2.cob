      *>--- conformance-case
      *> id: 2002-RV-15_20_3-1-2
      *> rules: [2002-RV-15.20.3-1, 2014-RV-15.22.3-1, 2014-RV-15.22-p1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.20.3 RV1 (DAY-TO-YYYYDDD function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DAYSTD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(7).
       PROCEDURE DIVISION.
           MOVE FUNCTION DAY-TO-YYYYDDD (10004, 20, 2002) TO R
           DISPLAY R
           MOVE FUNCTION DAY-TO-YYYYDDD (95005, -10, 2013) TO R
           DISPLAY R
           IF FUNCTION DAY-TO-YYYYDDD (23001, 20, 2002) =
              FUNCTION YEAR-TO-YYYY (FUNCTION INTEGER (23001 / 1000)
                 20 2002) * 1000 + FUNCTION MOD (23001 1000)
              DISPLAY "EQ" ELSE DISPLAY "NE" END-IF
           STOP RUN.
