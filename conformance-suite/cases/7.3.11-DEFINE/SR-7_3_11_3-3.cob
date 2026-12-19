      *>--- conformance-case
      *> id: SR-7_3_11_3-3
      *> rules: [SR-7.3.11.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.11.3 SR3 (DEFINE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE VAL1 AS 2 + 3 * 4
       >>DEFINE VAL2 AS (2 + 3) * 4
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTARITH.
       PROCEDURE DIVISION.
       >>IF VAL1 = 14
           DISPLAY "VAL1 IS 14"
       >>ELSE
           DISPLAY "VAL1 WRONG"
       >>END-IF
       >>IF VAL2 = 20
           DISPLAY "VAL2 IS 20"
       >>ELSE
           DISPLAY "VAL2 WRONG"
       >>END-IF
           STOP RUN.
