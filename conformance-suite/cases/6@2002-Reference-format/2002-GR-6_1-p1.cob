      *>--- conformance-case
      *> id: 2002-GR-6_1-p1
      *> rules: [2002-GR-6.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.1 p1 (Reference format). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INDTEST.
       PROCEDURE DIVISION.
      * DISPLAY "FIXED NOT SKIPPED"
           DISPLAY "ONE" *> DISPLAY "FLOATING NOT SKIPPED"
           *> DISPLAY "FLOATING LINE NOT SKIPPED"
           DISPLAY "TWO"
           STOP RUN.
