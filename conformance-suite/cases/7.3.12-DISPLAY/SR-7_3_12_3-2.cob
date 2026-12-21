      *>--- conformance-case
      *> id: SR-7_3_12_3-2
      *> rules: [SR-7.3.12.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.12.3 SR2 (DISPLAY directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE V AS 2 + 3 * 4
       >>DEFINE W AS (2 + 3) * 4
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTARITH.
       PROCEDURE DIVISION.
       >>IF V = 14
           DISPLAY "V IS 14"
       >>ELSE
           DISPLAY "V WRONG"
       >>END-IF
       >>IF W = 20
           DISPLAY "W IS 20"
       >>ELSE
           DISPLAY "W WRONG"
       >>END-IF
           STOP RUN.
