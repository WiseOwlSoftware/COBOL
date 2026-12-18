      *>--- conformance-case
      *> id: 2002-FMT-15_55_1
      *> rules: [2002-FMT-15.55.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.55.1 (NUMVAL-C function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMVALC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NUM   PIC 9(4)V99.
       01  WS-ED    PIC 9999.99.
       PROCEDURE DIVISION.
           COMPUTE WS-NUM = FUNCTION NUMVAL-C(" $1,234.56 ")
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           COMPUTE WS-NUM = FUNCTION NUMVAL-C("EUR1,234.56", "EUR")
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           COMPUTE WS-NUM =
               FUNCTION NUMVAL-C("eur12.50", "EUR" ANYCASE)
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           STOP RUN.
