      *>--- conformance-case
      *> id: SR-7_3_13_3-12
      *> rules: [SR-7.3.13.3-12]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.13.3 SR12 (EVALUATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE LVL AS 5
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALDIR.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>EVALUATE LVL
       >>WHEN 1 THROUGH 3
           DISPLAY "LOW"
       >>WHEN 4 THROUGH 6
           DISPLAY "MID"
       >>WHEN OTHER
           DISPLAY "HIGH"
       >>END-EVALUATE
       >>EVALUATE LVL + 10
       >>WHEN 0 THRU 14
           DISPLAY "UNDER"
       >>WHEN 15 THRU 20
           DISPLAY "IN RANGE"
       >>END-EVALUATE
           STOP RUN.
