      *>--- conformance-case
      *> id: AR-15_10_3-2
      *> rules: [AR-15.10.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.10.3 AR2 (ASIN function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ASINTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LO      PIC S9V9 VALUE -1.0.
       01 WS-HI      PIC S9V9 VALUE +1.0.
       01 WS-HALF    PIC S9V9 VALUE +0.5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION ASIN(WS-HI) > 1.5707
              AND FUNCTION ASIN(WS-HI) < 1.5709
              DISPLAY "ASIN(+1) OK"
           ELSE
              DISPLAY "ASIN(+1) BAD"
           END-IF
           IF FUNCTION ASIN(WS-LO) < -1.5707
              AND FUNCTION ASIN(WS-LO) > -1.5709
              DISPLAY "ASIN(-1) OK"
           ELSE
              DISPLAY "ASIN(-1) BAD"
           END-IF
           IF FUNCTION ASIN(WS-HALF) > 0.5235
              AND FUNCTION ASIN(WS-HALF) < 0.5237
              DISPLAY "ASIN(0.5) OK"
           ELSE
              DISPLAY "ASIN(0.5) BAD"
           END-IF
           STOP RUN.
