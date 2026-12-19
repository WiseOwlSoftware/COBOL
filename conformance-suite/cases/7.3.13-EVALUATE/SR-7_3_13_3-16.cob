      *>--- conformance-case
      *> id: SR-7_3_13_3-16
      *> rules: [SR-7.3.13.3-16]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.13.3 SR16 (EVALUATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE X AS 3
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVDIR.
       PROCEDURE DIVISION.
       >>EVALUATE X > 2
       >>WHEN TRUE
           DISPLAY "GT2"
       >>WHEN FALSE
           DISPLAY "LE2"
       >>END-EVALUATE
       >>EVALUATE X < 2
       >>WHEN TRUE
           DISPLAY "LT2"
       >>WHEN OTHER
           DISPLAY "NOT LT2"
       >>END-EVALUATE
           STOP RUN.
       END PROGRAM EVDIR.
