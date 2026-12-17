      *>--- conformance-case
      *> id: 2002-GR-7_1_1_2-p2
      *> rules: [2002-GR-7.1.1.2-p2]
      *> accept: [2002]
      *> files: [TMLIB.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.1.2 p2 (Text manipulation elements). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. TMTEST.
000300 PROCEDURE DIVISION.
000400     COPY TMLIB REPLACING ==DISPLAY "ONE"== BY ==DISPLAY "TWO"==.
000500     STOP RUN.
