      *>--- conformance-case
      *> id: SR-7_3_13_3-9
      *> rules: [SR-7.3.13.3-9]
      *> accept: {from: 2023}
      *> files: [NEST.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.13.3 SR9 (EVALUATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:7.3.13.3 SR9) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE LVL AS 2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVDIR.
       PROCEDURE DIVISION.
       >>EVALUATE LVL
       >>WHEN 2
           COPY NEST.
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
           STOP RUN.
