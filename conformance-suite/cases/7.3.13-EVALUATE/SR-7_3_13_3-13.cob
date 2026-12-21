      *>--- conformance-case
      *> id: SR-7_3_13_3-13
      *> rules: [SR-7.3.13.3-13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.13.3 SR13 (EVALUATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE CV AS 5
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVTHRU.
       PROCEDURE DIVISION.
       >>EVALUATE CV
       >>WHEN 1 THRU 4
           DISPLAY "A1"
       >>WHEN 5 THRU 9
           DISPLAY "A2"
       >>WHEN OTHER
           DISPLAY "A3"
       >>END-EVALUATE
       >>EVALUATE CV
       >>WHEN 1 THROUGH 4
           DISPLAY "B1"
       >>WHEN 5 THROUGH 9
           DISPLAY "B2"
       >>WHEN OTHER
           DISPLAY "B3"
       >>END-EVALUATE
           STOP RUN.
