      *>--- conformance-case
      *> id: SR-7_3_13_3-3
      *> rules: [SR-7.3.13.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.13.3 SR3 (EVALUATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE LVL AS 5
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVDIR.
       PROCEDURE DIVISION.
       >>EVALUATE LVL
       >>WHEN 1 THROUGH 4
           DISPLAY "LOW"
       >>WHEN 5 THROUGH 9
           DISPLAY "MID"
       >>WHEN OTHER
           DISPLAY "HIGH"
       >>END-EVALUATE
       >>EVALUATE LVL
       >>WHEN 5
           DISPLAY "EXACT"
       >>WHEN OTHER
           DISPLAY "NOT EXACT"
       >>END-EVALUATE
           STOP RUN.
