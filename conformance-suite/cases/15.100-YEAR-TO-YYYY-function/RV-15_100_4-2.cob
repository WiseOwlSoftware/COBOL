      *>--- conformance-case
      *> id: RV-15_100_4-2
      *> rules: [RV-15.100.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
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
       PROCEDURE DIVISION.
           MOVE FUNCTION YEAR-TO-YYYY (4, 23, 1995) TO WS-YEAR
           DISPLAY WS-YEAR
           MOVE FUNCTION YEAR-TO-YYYY (98, -15, 2008) TO WS-YEAR
           DISPLAY WS-YEAR
           MOVE FUNCTION YEAR-TO-YYYY (18, 23, 1995) TO WS-YEAR
           DISPLAY WS-YEAR
           MOVE FUNCTION YEAR-TO-YYYY (19, 23, 1995) TO WS-YEAR
           DISPLAY WS-YEAR
           STOP RUN.
