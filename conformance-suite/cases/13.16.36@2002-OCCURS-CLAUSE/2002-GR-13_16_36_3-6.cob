      *>--- conformance-case
      *> id: 2002-GR-13_16_36_3-6
      *> rules: [2002-GR-13.16.36.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.3 GR6 (OCCURS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCSCR.
       DATA DIVISION.
       SCREEN SECTION.
       01 SCR1.
          05 OCC-ITEM OCCURS 3 TIMES
             LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY SCR1
           STOP RUN.
