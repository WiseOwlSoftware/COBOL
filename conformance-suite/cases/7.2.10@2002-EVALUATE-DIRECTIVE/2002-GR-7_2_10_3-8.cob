      *>--- conformance-case
      *> id: 2002-GR-7_2_10_3-8
      *> rules: [2002-GR-7.2.10.3-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.10.3 GR8 (EVALUATE directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALDIR.
       >>DEFINE VAL AS 2
       PROCEDURE DIVISION.
       >>EVALUATE TRUE
       >>WHEN VAL = 1
           DISPLAY "ONE"
       >>WHEN VAL = 2
           DISPLAY "TWO"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
           DISPLAY "END"
           STOP RUN.
