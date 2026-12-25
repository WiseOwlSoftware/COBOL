      *>--- conformance-case
      *> id: RV-15_100_4-2
      *> rules: [RV-15.100.4-2, RV-15.100.1-p1, 2014-RV-15.93.3-2,
      *>    2014-RV-15.93-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.100.4 RV2 (YEAR-TO-YYYY function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. YTYTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-YEAR PIC 9(4).
       01  WS-YEAR-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION YEAR-TO-YYYY (4, 23, 1995) TO WS-YEAR
           MOVE WS-YEAR TO WS-YEAR-E
           DISPLAY WS-YEAR-E
           MOVE FUNCTION YEAR-TO-YYYY (98, -15, 2008) TO WS-YEAR
           MOVE WS-YEAR TO WS-YEAR-E
           DISPLAY WS-YEAR-E
           MOVE FUNCTION YEAR-TO-YYYY (18, 23, 1995) TO WS-YEAR
           MOVE WS-YEAR TO WS-YEAR-E
           DISPLAY WS-YEAR-E
           MOVE FUNCTION YEAR-TO-YYYY (19, 23, 1995) TO WS-YEAR
           MOVE WS-YEAR TO WS-YEAR-E
           DISPLAY WS-YEAR-E
           STOP RUN.
