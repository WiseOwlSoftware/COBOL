      *>--- conformance-case
      *> id: 2002-AR-15_31_2-1
      *> rules: [2002-AR-15.31.2-1, 2014-AR-15.33.2-1, 2014-FMT-15.33.1,
      *>    2002-FMT-15.31.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.31.2 AR1 (FACTORIAL function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FACTTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ARG    PIC 9(2) VALUE 0.
       01 WS-RES    PIC 9(3) VALUE 999.
       01  WS-RES-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-RES = FUNCTION FACTORIAL(WS-ARG)
           MOVE WS-RES TO WS-RES-E
           DISPLAY WS-RES-E
           MOVE 1 TO WS-ARG
           COMPUTE WS-RES = FUNCTION FACTORIAL(WS-ARG)
           MOVE WS-RES TO WS-RES-E
           DISPLAY WS-RES-E
           MOVE 5 TO WS-ARG
           COMPUTE WS-RES = FUNCTION FACTORIAL(WS-ARG)
           MOVE WS-RES TO WS-RES-E
           DISPLAY WS-RES-E
           STOP RUN.
