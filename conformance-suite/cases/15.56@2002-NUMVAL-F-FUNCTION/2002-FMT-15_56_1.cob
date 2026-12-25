      *>--- conformance-case
      *> id: 2002-FMT-15_56_1
      *> rules: [2002-FMT-15.56.1,
      *>    2002-AR-15.56.2-3, 2002-AR-15.56.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:15.56.1 (NUMVAL-F function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMVALF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A    PIC 9(5).
       01 WS-B    PIC -9.99.
       01 WS-C    PIC 9(3).99.
       01  WS-A-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-A = FUNCTION NUMVAL-F(" 1.5E+02 ")
           MOVE WS-A TO WS-A-E
           DISPLAY WS-A-E
           COMPUTE WS-B = FUNCTION NUMVAL-F("-2.5E-01")
           DISPLAY WS-B
           COMPUTE WS-C = FUNCTION NUMVAL-F("+ 12.34")
           DISPLAY WS-C
           STOP RUN.
