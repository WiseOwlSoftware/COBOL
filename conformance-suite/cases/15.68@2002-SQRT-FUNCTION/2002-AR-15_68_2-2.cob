      *>--- conformance-case
      *> id: 2002-AR-15_68_2-2
      *> rules: [2002-AR-15.68.2-2, 2014-AR-15.78.2-2,
      *>    AR-15.84.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:15.68.2 AR2 (SQRT function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SQRTTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9.
       01 WS-Z PIC 9.
       01  WS-R-E PIC X.
       01  WS-Z-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE WS-R ROUNDED = FUNCTION SQRT(16)
           COMPUTE WS-Z ROUNDED = FUNCTION SQRT(0)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           MOVE WS-Z TO WS-Z-E
           DISPLAY WS-Z-E
           STOP RUN.
