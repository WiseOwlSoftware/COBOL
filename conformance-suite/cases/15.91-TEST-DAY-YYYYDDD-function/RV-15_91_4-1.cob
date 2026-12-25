      *>--- conformance-case
      *> id: RV-15_91_4-1
      *> rules: [RV-15.91.4-1, RV-15.6-T21.85, 2014-RV-15.6-T22.78,
      *>    2014-RV-15.84.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.91.4 RV1 (TEST-DAY-YYYYDDD function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> F and G: 1900 has 365 days and 2000 has 366, so day 366 gives
      *> 2 and 0. They fail if every fourth year, or no century year,
      *> is a leap year.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDAY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       01  R-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION TEST-DAY-YYYYDDD (1600365) TO R
           MOVE R TO R-E
           DISPLAY "A " R-E
           MOVE FUNCTION TEST-DAY-YYYYDDD (2023366) TO R
           MOVE R TO R-E
           DISPLAY "B " R-E
           MOVE FUNCTION TEST-DAY-YYYYDDD (2023000) TO R
           MOVE R TO R-E
           DISPLAY "C " R-E
           MOVE FUNCTION TEST-DAY-YYYYDDD (2024366) TO R
           MOVE R TO R-E
           DISPLAY "D " R-E
           MOVE FUNCTION TEST-DAY-YYYYDDD (2023365) TO R
           MOVE R TO R-E
           DISPLAY "E " R-E
           MOVE FUNCTION TEST-DAY-YYYYDDD (1900366) TO R
           MOVE R TO R-E
           DISPLAY "F " R-E
           MOVE FUNCTION TEST-DAY-YYYYDDD (2000366) TO R
           MOVE R TO R-E
           DISPLAY "G " R-E
           STOP RUN.
