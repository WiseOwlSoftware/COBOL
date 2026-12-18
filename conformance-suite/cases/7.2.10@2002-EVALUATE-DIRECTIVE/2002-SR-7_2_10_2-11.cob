      *>--- conformance-case
      *> id: 2002-SR-7_2_10_2-11
      *> rules: [2002-SR-7.2.10.2-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.10.2 SR11 (EVALUATE directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE VAL AS 2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVDIR.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>EVALUATE VAL + 1
       >>WHEN 2
           DISPLAY "TWO"
       >>WHEN 3
           DISPLAY "THREE"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
       >>EVALUATE VAL
       >>WHEN 1 THROUGH 5
           DISPLAY "IN-RANGE"
       >>WHEN OTHER
           DISPLAY "OUT-RANGE"
       >>END-EVALUATE
           STOP RUN.
