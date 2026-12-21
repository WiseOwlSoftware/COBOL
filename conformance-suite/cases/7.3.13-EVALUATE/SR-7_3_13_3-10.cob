      *>--- conformance-case
      *> id: SR-7_3_13_3-10
      *> rules: [SR-7.3.13.3-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.13.3 SR10 (EVALUATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE X AS 2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALDIR.
       PROCEDURE DIVISION.
       >>EVALUATE X
       >>WHEN 1
           DISPLAY "ONE"
       >>WHEN 2
           DISPLAY "TWO"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
       >>EVALUATE X + 1
       >>WHEN 2
           DISPLAY "SUM-TWO"
       >>WHEN 3
           DISPLAY "SUM-THREE"
       >>WHEN OTHER
           DISPLAY "SUM-OTHER"
       >>END-EVALUATE
           STOP RUN.
