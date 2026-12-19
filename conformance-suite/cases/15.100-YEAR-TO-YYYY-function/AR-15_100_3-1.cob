      *>--- conformance-case
      *> id: AR-15_100_3-1
      *> rules: [AR-15.100.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.100.3 AR1 (YEAR-TO-YYYY function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. YTOY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-Y PIC 9(4).
       01  WS-Y-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION YEAR-TO-YYYY(5, 50, 2000) TO WS-Y
           MOVE WS-Y TO WS-Y-E
           DISPLAY WS-Y-E
           MOVE FUNCTION YEAR-TO-YYYY(99, 50, 2000) TO WS-Y
           MOVE WS-Y TO WS-Y-E
           DISPLAY WS-Y-E
           MOVE FUNCTION YEAR-TO-YYYY(0, 50, 2000) TO WS-Y
           MOVE WS-Y TO WS-Y-E
           DISPLAY WS-Y-E
           MOVE FUNCTION YEAR-TO-YYYY(50, 50, 2000) TO WS-Y
           MOVE WS-Y TO WS-Y-E
           DISPLAY WS-Y-E
           STOP RUN.
