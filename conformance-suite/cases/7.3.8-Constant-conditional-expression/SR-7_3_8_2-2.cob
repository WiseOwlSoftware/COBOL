      *>--- conformance-case
      *> id: SR-7_3_8_2-2
      *> rules: [SR-7.3.8.2-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.8.2 SR2 (Constant conditional expression). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCE01.
       PROCEDURE DIVISION.
       >>DEFINE X AS 3
       >>IF X + 2 * 2 = 7
           DISPLAY "PREC OK"
       >>ELSE
           DISPLAY "PREC BAD"
       >>END-IF
       >>IF (X + 2) * 2 = 10
           DISPLAY "PAREN OK"
       >>ELSE
           DISPLAY "PAREN BAD"
       >>END-IF
           STOP RUN.
