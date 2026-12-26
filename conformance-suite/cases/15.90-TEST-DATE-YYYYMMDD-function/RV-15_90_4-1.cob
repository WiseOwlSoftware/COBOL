      *>--- conformance-case
      *> id: RV-15_90_4-1
      *> rules: [RV-15.90.4-1, RV-15.6-T21.84, 2014-RV-15.6-T22.77,
      *>    2014-RV-15.83.3-1, 2002-RV-15.73.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:15.90.4 RV1 (TEST-DATE-YYYYMMDD function). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The number of days is that of the month of that year: April has
      *> 30, and February 2000 has 29 where February 1900 has 28.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       01  R-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION TEST-DATE-YYYYMMDD (16001231) TO R
           MOVE R TO R-E
           DISPLAY "A " R-E
           MOVE FUNCTION TEST-DATE-YYYYMMDD (20231301) TO R
           MOVE R TO R-E
           DISPLAY "B " R-E
           MOVE FUNCTION TEST-DATE-YYYYMMDD (20230029) TO R
           MOVE R TO R-E
           DISPLAY "C " R-E
           MOVE FUNCTION TEST-DATE-YYYYMMDD (20230229) TO R
           MOVE R TO R-E
           DISPLAY "D " R-E
           MOVE FUNCTION TEST-DATE-YYYYMMDD (20230100) TO R
           MOVE R TO R-E
           DISPLAY "E " R-E
           MOVE FUNCTION TEST-DATE-YYYYMMDD (19000229) TO R
           MOVE R TO R-E
           DISPLAY "F " R-E
           MOVE FUNCTION TEST-DATE-YYYYMMDD (20240229) TO R
           MOVE R TO R-E
           DISPLAY "G " R-E
           MOVE FUNCTION TEST-DATE-YYYYMMDD (99991231) TO R
           MOVE R TO R-E
           DISPLAY "H " R-E
           MOVE FUNCTION TEST-DATE-YYYYMMDD (20230430) TO R
           MOVE R TO R-E
           DISPLAY "I " R-E
           MOVE FUNCTION TEST-DATE-YYYYMMDD (20230431) TO R
           MOVE R TO R-E
           DISPLAY "J " R-E
           MOVE FUNCTION TEST-DATE-YYYYMMDD (20000229) TO R
           MOVE R TO R-E
           DISPLAY "K " R-E
           STOP RUN.
