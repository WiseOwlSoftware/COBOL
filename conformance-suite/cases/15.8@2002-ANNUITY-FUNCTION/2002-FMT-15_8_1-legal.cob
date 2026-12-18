      *>--- conformance-case
      *> id: 2002-FMT-15_8_1-legal
      *> rules: [2002-FMT-15.8.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.8.1 (ANNUITY function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ANNTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R1 PIC 9V99.
       01 WS-R2 PIC 9V99.
       01 WS-E1 PIC 9.99.
       01 WS-E2 PIC 9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-R1 ROUNDED = FUNCTION ANNUITY ( 0 4 )
           COMPUTE WS-R2 ROUNDED = FUNCTION ANNUITY ( 1 1 )
           MOVE WS-R1 TO WS-E1
           MOVE WS-R2 TO WS-E2
           DISPLAY WS-E1
           DISPLAY WS-E2
           STOP RUN.
