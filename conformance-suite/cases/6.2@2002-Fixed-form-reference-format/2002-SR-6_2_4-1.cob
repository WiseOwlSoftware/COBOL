      *>--- conformance-case
      *> id: 2002-SR-6_2_4-1
      *> rules: [2002-SR-6.2.4-1, 2014-SR-6.3.4-p2, 2014-GR-6.3.2-p1,
      *>    2002-SR-6.2.4-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:6.2.4 SR1 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTLIT.
       PROCEDURE DIVISION.
           DISPLAY "ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZ
      -    "END".
           STOP RUN.
