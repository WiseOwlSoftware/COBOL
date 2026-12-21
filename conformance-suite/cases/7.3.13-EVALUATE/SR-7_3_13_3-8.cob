      *>--- conformance-case
      *> id: SR-7_3_13_3-8
      *> rules: [SR-7.3.13.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.13.3 SR8 (EVALUATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE SEL AS 2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALDIR.
       PROCEDURE DIVISION.
       >>EVALUATE SEL
       >>WHEN 1
           DISPLAY "ONE"
       >>WHEN 2
       >>DEFINE FLAG AS 5
           DISPLAY "TWO-A"
           DISPLAY "TWO-B"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
       >>IF FLAG IS DEFINED
           DISPLAY "FLAG SET"
       >>ELSE
           DISPLAY "FLAG UNSET"
       >>END-IF
           STOP RUN.
