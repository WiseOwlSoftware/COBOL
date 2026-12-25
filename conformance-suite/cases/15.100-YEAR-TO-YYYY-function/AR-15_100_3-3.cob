      *>--- conformance-case
      *> id: AR-15_100_3-3
      *> rules: [AR-15.100.3-3, RV-15.100.1-p1, 2014-AR-15.93.2-3,
      *>    AR-15.100.3-5, 2014-AR-15.93.2-5, 2014-RV-15.93-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.100.3 AR3 (YEAR-TO-YYYY function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Y2YDEF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CD.
          05 WS-CY PIC 9(4).
          05 FILLER PIC X(17).
       01 WS-A1 PIC 99.
       01 WS-A2 PIC 99.
       01 WS-D1 PIC 99.
       01 WS-D2 PIC 99.
       01  WS-D1-E PIC Z9.
       01  WS-D2-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION CURRENT-DATE TO WS-CD
           COMPUTE WS-A1 = FUNCTION MOD(WS-CY + 50, 100)
           COMPUTE WS-A2 = FUNCTION MOD(WS-CY + 51, 100)
           COMPUTE WS-D1 = FUNCTION YEAR-TO-YYYY(WS-A1) - WS-CY
           COMPUTE WS-D2 = WS-CY - FUNCTION YEAR-TO-YYYY(WS-A2)
           MOVE WS-D1 TO WS-D1-E
           DISPLAY "D1=" WS-D1-E
           MOVE WS-D2 TO WS-D2-E
           DISPLAY "D2=" WS-D2-E
           IF FUNCTION YEAR-TO-YYYY(WS-A1) =
              FUNCTION YEAR-TO-YYYY(WS-A1, 50)
              DISPLAY "SAME"
           ELSE
              DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
