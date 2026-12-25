      *>--- conformance-case
      *> id: 2002-SR-6_3_4-p1
      *> rules: [2002-SR-6.3.4-p1, 2002-SR-6.3.4-p2, 2002-GR-6.3.4-p3]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:6.3.4 p1 (Free-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>SOURCE FORMAT IS FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. DBGFREE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "START"
      >>D DISPLAY "DEBUG"
    DISPLAY "END"
    STOP RUN.
