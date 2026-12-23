      *>--- conformance-case
      *> id: 2002-GR-7-T2_10-2
      *> rules: [2002-GR-7-T2.10, 2014-GR-7.1-T1.16]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7 Table 2 row 10 (Compiler directing facility). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:7.1 step 1: SOURCE FORMAT directives in the false path of an IF
      *> directive shall be processed to interpret input lines (text-manipulation
      *> stage, Table 2). The free-format lines after the false path are
      *> only read correctly if the switch inside it took effect.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SFFALSE.
       >>DEFINE X AS 1
       PROCEDURE DIVISION.
       >>IF X = 2
       >>SOURCE FORMAT IS FREE
       DISPLAY "NEVER"
>>END-IF
DISPLAY "FREE OK"
STOP RUN.
