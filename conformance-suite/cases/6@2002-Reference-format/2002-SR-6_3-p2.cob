      *>--- conformance-case
      *> id: 2002-SR-6_3-p2
      *> rules: [2002-SR-6.3-p2, 2014-SR-6.4-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:6.3 p2 (Reference format). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FREEDEMO.
       >>SOURCE FORMAT IS FREE
PROCEDURE DIVISION.
DISPLAY "FREE-OK" *> floating comment indicator ends this line
DISPLAY "COL1"
STOP RUN.
