      *>--- conformance-case
      *> id: 2002-SR-6_3_3-p1
      *> rules: [2002-SR-6.3.3-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.3.3 p1 (Free-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>SOURCE FORMAT IS FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. CMTTEST.
PROCEDURE DIVISION.
DISPLAY "A" *> DISPLAY "B". *" junk
DISPLAY "C".
STOP RUN.
