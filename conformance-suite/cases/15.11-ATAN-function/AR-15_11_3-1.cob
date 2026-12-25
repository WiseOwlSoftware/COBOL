      *>--- conformance-case
      *> id: AR-15_11_3-1
      *> rules: [AR-15.11.3-1, RV-15.6-T21.5, RV-15.11.1-p2,
      *>    2014-RV-15.6-T22.5, 2014-AR-15.11.2-1, 2014-RV-15.11.3-1,
      *>    2002-RV-15.5-T22.5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:15.11.3 AR1 (ATAN function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> An argument need not be an integer (§2023:15.6 Table 21,
      *> Num1): the arctangent of 0.5 is 0.46364..., and that of its
      *> integer part is 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ATANTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ZERO    PIC S9V99 VALUE 0.
       01 WS-ONE     PIC S9V99 VALUE 1.
       01 WS-NEG     PIC S9V99 VALUE -1.
       01 WS-HALF    PIC S9V99 VALUE 0.5.
       01 WS-E       PIC -9.9999.
       PROCEDURE DIVISION.
           IF FUNCTION ATAN (WS-ZERO) = 0
               DISPLAY "ATAN0 ZERO"
           ELSE
               DISPLAY "ATAN0 WRONG"
           END-IF
           IF FUNCTION ATAN (WS-ONE) > 0.785
              AND FUNCTION ATAN (WS-ONE) < 0.786
               DISPLAY "ATAN1 OK"
           ELSE
               DISPLAY "ATAN1 WRONG"
           END-IF
           IF FUNCTION ATAN (WS-NEG) < -0.785
              AND FUNCTION ATAN (WS-NEG) > -0.786
               DISPLAY "ATANM1 OK"
           ELSE
               DISPLAY "ATANM1 WRONG"
           END-IF
           COMPUTE WS-E ROUNDED = FUNCTION ATAN (WS-HALF)
           DISPLAY "ATAN " WS-E
           STOP RUN.
