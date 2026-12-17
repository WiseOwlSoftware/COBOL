      *>--- conformance-case
      *> id: 2002-GR-7-T2_10
      *> rules: [2002-GR-7-T2.10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7 Table 2 row 10 (Compiler directing facility). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SFTEST.
       PROCEDURE DIVISION.
       >>SOURCE FORMAT IS FREE
DISPLAY "FREE OK"
STOP RUN.
