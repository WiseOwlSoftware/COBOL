      *>--- conformance-case
      *> id: GR-7_3_13_4-4
      *> rules: [GR-7.3.13.4-4, 2014-FMT-7.3.10.1,
      *>    2014-GR-7.3.10.3-4, GR-7.3.5-p1, 2002-GR-7.2.10.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.4 GR4 (EVALUATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE X AS 5
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALDIR.
       PROCEDURE DIVISION.
       >>EVALUATE X
       >>WHEN 1 THROUGH 3
           DISPLAY "LOW"
       >>WHEN 4 THROUGH 6
           DISPLAY "MID"
       >>WHEN 5
           DISPLAY "FIVE"
       >>WHEN OTHER
           DISPLAY "OTHER-1"
       >>END-EVALUATE
       >>EVALUATE X + 2
       >>WHEN 6
           DISPLAY "SIX"
       >>WHEN 7
           DISPLAY "SEVEN"
       >>WHEN OTHER
           DISPLAY "OTHER-2"
       >>END-EVALUATE
           STOP RUN.
