      *>--- conformance-case
      *> id: SR-7_3_12_3-3
      *> rules: [SR-7.3.12.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.12.3 SR3 (DISPLAY directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLEXP.
       PROCEDURE DIVISION.
       >>DEFINE X AS 5
       >>IF X > 3 AND X < 10
           DISPLAY "IN RANGE"
       >>ELSE
           DISPLAY "OUT OF RANGE"
       >>END-IF
       >>IF Y IS DEFINED OR NOT X = 5
           DISPLAY "BAD"
       >>ELSE
           DISPLAY "OK"
       >>END-IF
       >>IF (X >= 5 AND X <= 5) OR Y IS DEFINED
           DISPLAY "PAREN TRUE"
       >>ELSE
           DISPLAY "PAREN FALSE"
       >>END-IF
           STOP RUN.
