      *>--- conformance-case
      *> id: RV-15_100_4-1
      *> rules: [RV-15.100.4-1, RV-15.100.1-p1, RV-15.6-T21.94,
      *>    2014-RV-15.93.3-1, 2014-RV-15.93.3-2, 2014-RV-15.93-p1,
      *>    2014-RV-15.6-T22.87, 2002-RV-15.5-T22.76,
      *>    2002-RV-15.81.3-1, 2002-RV-15.81.3-2, RV-15.100.4-2,
      *>    2002-RV-15.81-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:15.100.4 RV1 (YEAR-TO-YYYY function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. YRTOYYYY.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-YEAR PIC 9(4).
       01  WS-YEAR-E PIC ZZZ9.
000600 PROCEDURE DIVISION.
000700     MOVE FUNCTION YEAR-TO-YYYY(45, 50, 1995) TO WS-YEAR
           MOVE WS-YEAR TO WS-YEAR-E
000800     DISPLAY WS-YEAR-E
000900     MOVE FUNCTION YEAR-TO-YYYY(46, 50, 1995) TO WS-YEAR
           MOVE WS-YEAR TO WS-YEAR-E
001000     DISPLAY WS-YEAR-E
001100     MOVE FUNCTION YEAR-TO-YYYY(10, 10, 2000) TO WS-YEAR
           MOVE WS-YEAR TO WS-YEAR-E
001200     DISPLAY WS-YEAR-E
001300     MOVE FUNCTION YEAR-TO-YYYY(11, 10, 2000) TO WS-YEAR
           MOVE WS-YEAR TO WS-YEAR-E
001400     DISPLAY WS-YEAR-E
001500     MOVE FUNCTION YEAR-TO-YYYY(4, 50, 1995) TO WS-YEAR
           MOVE WS-YEAR TO WS-YEAR-E
001600     DISPLAY WS-YEAR-E
001700     STOP RUN.
