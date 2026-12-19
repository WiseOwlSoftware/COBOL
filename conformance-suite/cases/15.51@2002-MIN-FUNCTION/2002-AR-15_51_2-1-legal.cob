      *>--- conformance-case
      *> id: 2002-AR-15_51_2-1-legal
      *> rules: [2002-AR-15.51.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.51.2 AR1 (MIN function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MINTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC 9(3) VALUE 42.
       01 N2 PIC 9(3) VALUE 7.
       01 N3 PIC 9(3) VALUE 100.
       01 S1 PIC S9(3) VALUE -5.
       01 R PIC 9(3).
       01 RS PIC -9(3).
       01  R-E PIC ZZ9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION MIN(N1 N2 N3)
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE RS = FUNCTION MIN(N1 S1 N2)
           DISPLAY RS
           STOP RUN.
