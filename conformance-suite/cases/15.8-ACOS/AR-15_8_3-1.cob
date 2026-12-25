      *>--- conformance-case
      *> id: AR-15_8_3-1
      *> rules: [AR-15.8.3-1, RV-15.6-T21.2, GR-15.6-p2, GR-15.6-p7,
      *>    RV-15.8.1-p2, 2014-RV-15.6-T22.2, 2014-AR-15.8.2-1,
      *>    2014-AR-15.8.2-2, 2014-RV-15.8.3-1, RV-15.8.4-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.8.3 AR1 (ACOS function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACOSTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC S9V9 VALUE 0.
       01 WS-R PIC S9V9(6).
       PROCEDURE DIVISION.
           COMPUTE WS-R = FUNCTION ACOS(WS-X)
           IF WS-R > 1.5707 AND WS-R < 1.5708
              DISPLAY "ACOS0 OK"
           ELSE
              DISPLAY "ACOS0 BAD"
           END-IF
           COMPUTE WS-R = FUNCTION ACOS(-1)
           IF WS-R > 3.14159 AND WS-R < 3.1416
              DISPLAY "ACOSM1 OK"
           ELSE
              DISPLAY "ACOSM1 BAD"
           END-IF
           STOP RUN.
