      *>--- conformance-case
      *> id: 2002-RV-15_51_3-1
      *> rules: [2002-RV-15.51.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.51.3 RV1 (MIN function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MINTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A      PIC S9    VALUE 4.
       01 WS-B      PIC S9    VALUE -2.
       01 WS-C      PIC S9    VALUE 7.
       01 WS-RES    PIC S9.
       01 WS-ED     PIC -9.
       01 WS-DEC    PIC 9V99.
       01 WS-DED    PIC 9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-RES = FUNCTION MIN (WS-A WS-B WS-C)
           MOVE WS-RES TO WS-ED
           DISPLAY WS-ED
           COMPUTE WS-DEC = FUNCTION MIN (1.5 1.25 2)
           MOVE WS-DEC TO WS-DED
           DISPLAY WS-DED
           COMPUTE WS-RES = FUNCTION MIN (9 3 5 3 8)
           MOVE WS-RES TO WS-ED
           DISPLAY WS-ED
           STOP RUN.
