      *>--- conformance-case
      *> id: SR-7_3_13_3-15
      *> rules: [SR-7.3.13.3-15]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.13.3 SR15 (EVALUATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALDIR.
       >>DEFINE LEVELX AS 2
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>EVALUATE TRUE
       >>WHEN LEVELX = 1
           DISPLAY "ONE"
       >>WHEN LEVELX = 2
           DISPLAY "TWO"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
       >>EVALUATE LEVELX > 1
       >>WHEN TRUE
           DISPLAY "GT"
       >>WHEN FALSE
           DISPLAY "LE"
       >>END-EVALUATE
           STOP RUN.
