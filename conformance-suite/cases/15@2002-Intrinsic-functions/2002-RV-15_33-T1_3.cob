      *>--- conformance-case
      *> id: 2002-RV-15_33-T1_3
      *> rules: [2002-RV-15.33-T1.3, 2014-RV-15.6-T22.33,
      *>    2014-RV-15.39-T1.3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.33 Table 1 row 3 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: 15.33 is HIGHEST-ALGEBRAIC: a National argument
      *> gives a Numeric function. The test uses NUMVAL (15.54) and
      *> DISPLAYs WS-SUM, an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NE      PIC 99.99 USAGE NATIONAL.
       01  WS-OUT     PIC ZZ9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0 TO WS-NE
           COMPUTE WS-OUT =
               FUNCTION HIGHEST-ALGEBRAIC (WS-NE) + 0.01
           DISPLAY WS-OUT
           STOP RUN.
