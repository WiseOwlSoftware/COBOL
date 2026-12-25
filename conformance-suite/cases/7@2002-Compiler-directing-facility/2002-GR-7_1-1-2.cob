      *>--- conformance-case
      *> id: 2002-GR-7_1-1-2
      *> rules: [2002-GR-7.1-1, 2014-GR-7.2-p6, GR-7.2.1-p7,
      *>    GR-7.2.1-p8, 2002-GR-6.4-p1, 2014-GR-6.5-p1, GR-6.5-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:7.1 GR1 (Compiler directing facility). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:7.1 GR1: a SOURCE FORMAT directive in a false path is
      *> processed to interpret input lines: the lines after it are free.
       >>DEFINE X AS 0
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCFMT.
       PROCEDURE DIVISION.
       >>IF X = 1
       >>SOURCE FORMAT FREE
       >>END-IF
DISPLAY "FREE-AFTER-FALSE-PATH".
STOP RUN.
