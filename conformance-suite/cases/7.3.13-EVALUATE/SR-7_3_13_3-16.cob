      *>--- conformance-case
      *> id: SR-7_3_13_3-16
      *> rules: [SR-7.3.13.3-16, 2014-SR-7.3.10.2-16, GR-7.3.13.4-9,
      *>    2014-GR-7.3.10.3-9]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR16 (EVALUATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: a constant conditional expression is the
      *> operand of a WHEN of Format 2, >>EVALUATE TRUE (§2023:7.3.13.2
      *> Format 2).
       >>DEFINE X AS 3
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVDIR.
       PROCEDURE DIVISION.
       >>EVALUATE TRUE
       >>WHEN X > 2
           DISPLAY "GT2"
       >>WHEN OTHER
           DISPLAY "LE2"
       >>END-EVALUATE
       >>EVALUATE TRUE
       >>WHEN X < 2
           DISPLAY "LT2"
       >>WHEN OTHER
           DISPLAY "NOT LT2"
       >>END-EVALUATE
           STOP RUN.
       END PROGRAM EVDIR.
