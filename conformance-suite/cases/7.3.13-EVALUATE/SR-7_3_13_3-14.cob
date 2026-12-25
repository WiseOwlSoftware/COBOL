      *>--- conformance-case
      *> id: SR-7_3_13_3-14
      *> rules: [SR-7.3.13.3-14, SR-7.3.6.1-p1, 2014-FMT-7.3.10.1,
      *>    2014-GR-7.3.10.3-4, 2014-SR-7.3.10.2-14, FMT-7.3.13.2,
      *>    GR-7.3.13.4-4, 2002-GR-7.2.10.3-4, 2002-SR-7.2.5-p1,
      *>    2014-SR-7.3.5-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR14 (EVALUATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE CNT-VAL AS 3
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALDIR.
       PROCEDURE DIVISION.
       >>EVALUATE CNT-VAL * 2 + 1
       >>WHEN 1 THROUGH 5
           DISPLAY "LOW"
       >>WHEN 3 + 4
           DISPLAY "SEVEN"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
       >>EVALUATE CNT-VAL - 1
       >>WHEN 0 THROUGH 1
           DISPLAY "A"
       >>WHEN 1 + 1 THROUGH 2 * 4
           DISPLAY "B"
       >>WHEN OTHER
           DISPLAY "C"
       >>END-EVALUATE
           STOP RUN.
