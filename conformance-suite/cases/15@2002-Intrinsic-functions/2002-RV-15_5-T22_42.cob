      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_42
      *> rules: [2002-RV-15.5-T22.42, 2014-RV-15.6-T22.49]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 42 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION MAX("APPLE" "PEACH" "GRAPE").
           MOVE FUNCTION MAX(3 9 4) TO W.
           DISPLAY W.
           STOP RUN.
