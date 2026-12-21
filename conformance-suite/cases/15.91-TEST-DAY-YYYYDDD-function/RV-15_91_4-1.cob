      *>--- conformance-case
      *> id: RV-15_91_4-1
      *> rules: [RV-15.91.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.91.4 RV1 (TEST-DAY-YYYYDDD function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDAY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION.
           MOVE FUNCTION TEST-DAY-YYYYDDD (1600365) TO R
           DISPLAY "A " R
           MOVE FUNCTION TEST-DAY-YYYYDDD (2023366) TO R
           DISPLAY "B " R
           MOVE FUNCTION TEST-DAY-YYYYDDD (2023000) TO R
           DISPLAY "C " R
           MOVE FUNCTION TEST-DAY-YYYYDDD (2024366) TO R
           DISPLAY "D " R
           MOVE FUNCTION TEST-DAY-YYYYDDD (2023365) TO R
           DISPLAY "E " R
           STOP RUN.
