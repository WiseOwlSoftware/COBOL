      *>--- conformance-case
      *> id: 2002-FMT-13_16_1_1
      *> rules: [2002-FMT-13.16.1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.1.1 (ALIGNED clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 B1 PIC 1 USAGE BIT ALIGNED.
       PROCEDURE DIVISION.
           MOVE B"1" TO B1
           IF B1 = B"1"
              DISPLAY "ALIGNED OK"
           END-IF
           STOP RUN.
