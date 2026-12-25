      *>--- conformance-case
      *> id: AR-15_55_3-1
      *> rules: [AR-15.55.3-1, RV-15.6-T21.49, 2014-RV-15.6-T22.45,
      *>    2014-AR-15.51.2-1, 2014-RV-15.51.3-1, 2014-RV-15.51-p2,
      *>    2014-FMT-15.51.1, RV-15.55.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:15.55.3 AR1 (LOG function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOGARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ONE   PIC 9 VALUE 1.
       01 WS-TEN   PIC 99 VALUE 10.
       PROCEDURE DIVISION.
           IF FUNCTION LOG(WS-ONE) = 0
               DISPLAY "LOG1 ZERO"
           ELSE
               DISPLAY "LOG1 NONZERO"
           END-IF
           IF FUNCTION LOG(WS-TEN) > 2 AND
              FUNCTION LOG(WS-TEN) < 3
               DISPLAY "LOG10 IN RANGE"
           ELSE
               DISPLAY "LOG10 OUT OF RANGE"
           END-IF
           STOP RUN.
