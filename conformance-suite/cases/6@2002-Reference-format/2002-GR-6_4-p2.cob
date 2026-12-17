      *>--- conformance-case
      *> id: 2002-GR-6_4-p2
      *> rules: [2002-GR-6.4-p2]
      *> accept: [2002]
      *> files: [ORDLIB.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.4 p2 (Reference format). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ORDTEST.
000300 PROCEDURE DIVISION.
000400     DISPLAY "A".
000500     COPY ORDLIB.
000600     DISPLAY "D".
000700     STOP RUN.
