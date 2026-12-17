      *>--- conformance-case
      *> id: 2002-SR-7_2_10_2-8
      *> rules: [2002-SR-7.2.10.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.10.2 SR8 (EVALUATE directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVDIR.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>DEFINE X AS 2
       >>EVALUATE X
       >>WHEN 1
           DISPLAY "ONE"
       >>WHEN 2
       >>DEFINE Y AS 5
           DISPLAY "TWO-A"
           DISPLAY "TWO-B"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
       >>IF Y = 5
           DISPLAY "Y DEFINED"
       >>ELSE
           DISPLAY "Y NOT DEFINED"
       >>END-IF
           STOP RUN.
