      *>--- conformance-case
      *> id: 2002-SR-7_2_10_2-15
      *> rules: [2002-SR-7.2.10.2-15]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.10.2 SR15 (EVALUATE directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVDIR.
       PROCEDURE DIVISION.
       >>DEFINE LVL AS 5
       >>EVALUATE TRUE
       >>WHEN LVL < 3
           DISPLAY "WRONG"
       >>WHEN LVL > 3 AND LVL IS DEFINED
           DISPLAY "BIG"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
       >>EVALUATE FALSE
       >>WHEN LVL = 5
           DISPLAY "FIVE"
       >>WHEN LVL = 6
           DISPLAY "NOT SIX"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
           STOP RUN.
