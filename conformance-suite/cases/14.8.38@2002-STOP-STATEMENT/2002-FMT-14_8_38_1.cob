      *>--- conformance-case
      *> id: 2002-FMT-14_8_38_1
      *> rules: [2002-FMT-14.8.38.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.38.1 (STOP statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. STOPTEST.
000300 PROCEDURE DIVISION.
000400     DISPLAY "BEFORE STOP"
000500     STOP RUN WITH NORMAL STATUS 0.
