      *>--- conformance-case
      *> id: 2002-SR-6_3_1-p4
      *> rules: [2002-SR-6.3.1-p4, 2014-SR-6.4.1-p4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.3.1 p4 (Free-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITCONT.
       PROCEDURE DIVISION.
       >>SOURCE FORMAT IS FREE
DISPLAY "HELLO, "-
*> a comment line between the parts of the literal

"WORLD"
STOP RUN.
