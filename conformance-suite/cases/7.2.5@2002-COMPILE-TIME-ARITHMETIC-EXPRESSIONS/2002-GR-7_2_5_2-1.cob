      *>--- conformance-case
      *> id: 2002-GR-7_2_5_2-1
      *> rules: [2002-GR-7.2.5.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.5.2 GR1 (Compile-time arithmetic expressions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTARITH.
       PROCEDURE DIVISION.
       >>IF 2 + 3 * 4 = 14
           DISPLAY "PREC OK"
       >>ELSE
           DISPLAY "PREC BAD"
       >>END-IF
       >>IF 7 / 2 * 2 = 7
           DISPLAY "STD OK"
       >>ELSE
           DISPLAY "STD BAD"
       >>END-IF
           STOP RUN.
