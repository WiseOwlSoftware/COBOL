      *>--- conformance-case
      *> id: 2002-GR-7-p2
      *> rules: [2002-GR-7-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7 p2 (Compiler directing facility). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TWOSTG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           REPLACE ==SHOW-IT== BY ==DISPLAY==.
           SHOW-IT "STAGE ONE"
           REPLACE OFF.
           DISPLAY "STAGE TWO"
           STOP RUN.
