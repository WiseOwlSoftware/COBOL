      *>--- conformance-case
      *> id: 2002-GR-7_1-2-2
      *> rules: [2002-GR-7.1-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:7.1 GR2 (Compiler directing facility). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DORD.
       >>DEFINE X AS 1
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF X = 1
           DISPLAY "FIRST ONE"
       >>END-IF
       >>DEFINE X AS 2 OVERRIDE
       >>IF X = 2
           DISPLAY "SECOND TWO"
       >>END-IF
       >>IF X = 1
           DISPLAY "WRONG"
       >>END-IF
           STOP RUN.
