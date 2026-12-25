      *>--- conformance-case
      *> id: AR-15_34_3-1
      *> rules: [AR-15.34.3-1, RV-15.34.1-p1, RV-15.6-T21.28,
      *>    2014-AR-15.31.2-1, 2014-RV-15.31.3-1, RV-15.34.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:15.34.3 AR1 (EXP function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ARG PIC 9 VALUE 1.
       01 WS-ARG2 PIC S9V9 VALUE +2.0.
       PROCEDURE DIVISION.
           IF FUNCTION EXP(WS-ARG) > 2.718
              AND FUNCTION EXP(WS-ARG) < 2.719
               DISPLAY "EXP1 OK"
           ELSE
               DISPLAY "EXP1 BAD"
           END-IF
           IF FUNCTION EXP(WS-ARG2) > 7.389
              AND FUNCTION EXP(WS-ARG2) < 7.390
               DISPLAY "EXP2 OK"
           ELSE
               DISPLAY "EXP2 BAD"
           END-IF
           STOP RUN.
