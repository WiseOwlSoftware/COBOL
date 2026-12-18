      *>--- conformance-case
      *> id: 2002-SR-7_2_10_2-12
      *> rules: [2002-SR-7.2.10.2-12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.10.2 SR12 (EVALUATE directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE VAL AS 5
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVTHRU.
       PROCEDURE DIVISION.
       >>EVALUATE VAL
       >>WHEN 1 THROUGH 3
           DISPLAY "LOW"
       >>WHEN 4 THROUGH 6
           DISPLAY "MID"
       >>WHEN OTHER
           DISPLAY "HIGH"
       >>END-EVALUATE
           STOP RUN.
