      *>--- conformance-case
      *> id: 2002-FMT-15_30_1
      *> rules: [2002-FMT-15.30.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.30.1 (EXP10 function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXP10T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N        PIC 9(4).
       01 F        PIC 9V99.
       01 FE       PIC 9.99.
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE N ROUNDED = FUNCTION EXP10 (3)
           MOVE N TO N-E
           DISPLAY N-E
           COMPUTE F ROUNDED = FUNCTION EXP10 (-1)
           MOVE F TO FE
           DISPLAY FE
           IF FUNCTION EXP10 (2) > 99.99 AND < 100.01
              DISPLAY "OK"
           ELSE
              DISPLAY "BAD"
           END-IF
           STOP RUN.
