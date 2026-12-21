      *>--- conformance-case
      *> id: RV-15_90_4-1
      *> rules: [RV-15.90.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.90.4 RV1 (TEST-DATE-YYYYMMDD function). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION.
           MOVE FUNCTION TEST-DATE-YYYYMMDD (16001231) TO R
           DISPLAY "A " R
           MOVE FUNCTION TEST-DATE-YYYYMMDD (20231301) TO R
           DISPLAY "B " R
           MOVE FUNCTION TEST-DATE-YYYYMMDD (20230029) TO R
           DISPLAY "C " R
           MOVE FUNCTION TEST-DATE-YYYYMMDD (20230229) TO R
           DISPLAY "D " R
           MOVE FUNCTION TEST-DATE-YYYYMMDD (20230100) TO R
           DISPLAY "E " R
           MOVE FUNCTION TEST-DATE-YYYYMMDD (19000229) TO R
           DISPLAY "F " R
           MOVE FUNCTION TEST-DATE-YYYYMMDD (20240229) TO R
           DISPLAY "G " R
           MOVE FUNCTION TEST-DATE-YYYYMMDD (99991231) TO R
           DISPLAY "H " R
           STOP RUN.
