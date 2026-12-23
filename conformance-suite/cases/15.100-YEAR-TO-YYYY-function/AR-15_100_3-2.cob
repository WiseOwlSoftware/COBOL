      *>--- conformance-case
      *> id: AR-15_100_3-2
      *> rules: [AR-15.100.3-2, 2014-AR-15.93.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.100.3 AR2 (YEAR-TO-YYYY function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. YTYTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-WINDOW   PIC 9(2) VALUE 50.
       01  WS-RESULT   PIC 9(4).
       01  WS-RESULT-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE WS-RESULT = FUNCTION YEAR-TO-YYYY(4, 50, 1995)
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           COMPUTE WS-RESULT =
               FUNCTION YEAR-TO-YYYY(98, WS-WINDOW, 1995)
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           COMPUTE WS-RESULT = FUNCTION YEAR-TO-YYYY(45, 50, 1995)
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           COMPUTE WS-RESULT = FUNCTION YEAR-TO-YYYY(46, 50, 1995)
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           STOP RUN.
