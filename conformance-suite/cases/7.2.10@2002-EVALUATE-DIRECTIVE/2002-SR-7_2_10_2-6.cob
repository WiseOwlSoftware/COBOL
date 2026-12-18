      *>--- conformance-case
      *> id: 2002-SR-7_2_10_2-6
      *> rules: [2002-SR-7.2.10.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.10.2 SR6 (EVALUATE directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE CV-X AS 2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVDIR.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>EVALUATE CV-X
       >>WHEN 2
           DISPLAY "TWO"
       >>WHEN OTHER
           DISPLAY "NOT-TWO"
       >>END-EVALUATE
       >>EVALUATE CV-X
       >>WHEN 1
           DISPLAY "ONE"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
           STOP RUN.
