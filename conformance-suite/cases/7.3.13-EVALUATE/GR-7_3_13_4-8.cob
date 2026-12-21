      *>--- conformance-case
      *> id: GR-7_3_13_4-8
      *> rules: [GR-7.3.13.4-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.13.4 GR8 (EVALUATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE LEVEL-VAR AS 2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALDIR.
       PROCEDURE DIVISION.
       >>EVALUATE TRUE
       >>WHEN LEVEL-VAR = 1
           DISPLAY "ONE"
       >>WHEN LEVEL-VAR = 2
           DISPLAY "TWO"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
           DISPLAY "DONE"
           STOP RUN.
