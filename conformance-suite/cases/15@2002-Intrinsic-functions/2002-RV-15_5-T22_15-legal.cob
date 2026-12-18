      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_15-legal
      *> rules: [2002-RV-15.5-T22.15]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 15 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DAYYYYW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9(5).
       PROCEDURE DIVISION.
           COMPUTE WS-R = FUNCTION MOD
               (FUNCTION DAY-TO-YYYYDDD (95001, 50, 1990), 100000)
           DISPLAY WS-R
           COMPUTE WS-R = FUNCTION MOD
               (FUNCTION DAY-TO-YYYYDDD (10032, 50, 1990), 100000)
           DISPLAY WS-R
           STOP RUN.
