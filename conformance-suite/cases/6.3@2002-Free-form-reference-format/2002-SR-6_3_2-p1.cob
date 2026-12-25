      *>--- conformance-case
      *> id: 2002-SR-6_3_2-p1
      *> rules: [2002-SR-6.3.2-p1, 2014-SR-6.4.2-p1, 2014-SR-6.4.1-p1,
      *>    SR-6.4.3-p1, 2002-SR-6.3.1-p1, SR-6.4.2-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:6.3.2 p1 (Free-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>SOURCE FORMAT IS FREE
IDENTIFICATION DIVISION.

PROGRAM-ID. BLANKS.
   
PROCEDURE DIVISION.

MAIN-PARA.
    DISPLAY

        "BLANK OK"
      
    .

    STOP RUN.
