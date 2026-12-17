      *>--- conformance-case
      *> id: 2002-AR-15_68_2-2
      *> rules: [2002-AR-15.68.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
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
       PROCEDURE DIVISION.
           COMPUTE WS-R ROUNDED = FUNCTION SQRT(16)
           COMPUTE WS-Z ROUNDED = FUNCTION SQRT(0)
           DISPLAY WS-R
           DISPLAY WS-Z
           STOP RUN.
