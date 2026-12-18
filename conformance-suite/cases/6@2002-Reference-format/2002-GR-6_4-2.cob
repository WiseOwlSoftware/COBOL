      *>--- conformance-case
      *> id: 2002-GR-6_4-2
      *> rules: [2002-GR-6.4-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.4 GR2 (Reference format). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CMTTEST.
000300 PROCEDURE DIVISION.
000400     DISPLAY "A"
000500*    DISPLAY "X"
000600
000700         "B".
000800*    DISPLAY "Y".
000900     DISPLAY "C".
001000     STOP RUN.
