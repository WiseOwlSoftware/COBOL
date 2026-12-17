      *>--- conformance-case
      *> id: 2002-GR-7_1-2
      *> rules: [2002-GR-7.1-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1 GR2 (Compiler directing facility). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDF1.
       >>DEFINE X AS 1
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF X = 1
           DISPLAY "X IS ONE"
       >>ELSE
           DISPLAY "X IS NOT ONE"
       >>END-IF
           STOP RUN.
