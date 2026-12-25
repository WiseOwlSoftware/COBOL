      *>--- conformance-case
      *> id: 2002-FMT-15_39_1-legal
      *> rules: [2002-FMT-15.39.1, 1989-FMT-A.2.19.2]
      *> accept: [85, 2002]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §2002:15.39.1 (LENGTH function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LENTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A        PIC X(5) VALUE "HELLO".
       01  WS-G.
           05  WS-G1   PIC X(3).
           05  WS-G2   PIC X(4).
       01  WS-N        PIC 9(3).
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-N = FUNCTION LENGTH ( WS-A )
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           COMPUTE WS-N = FUNCTION LENGTH ( WS-G )
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           COMPUTE WS-N = FUNCTION LENGTH ( "ABC" )
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
