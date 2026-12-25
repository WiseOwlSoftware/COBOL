      *>--- conformance-case
      *> id: 2002-SR-13_16_36_2-13
      *> rules: [2002-SR-13.16.36.2-13, 2014-SR-13.18.38.2-14,
      *>    SR-13.18.38.3-14]
      *> accept: {from: 2002}
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.36.2 SR13 (OCCURS clause). An output test: the
      *> program must translate and run at 2002 where the implementor
      *> supports the screen facility, the optional module A.4.2, and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCROCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T PIC X(3) VALUE "ABC".
       SCREEN SECTION.
       01 SCR-1.
          05 LINE 1 COLUMN 1 VALUE "HDR".
          05 SCR-ITEM OCCURS 3 TIMES COLUMN PLUS 2 VALUE "*".
       PROCEDURE DIVISION.
           DISPLAY "COLUMN PLUS WITH OCCURS OK".
           DISPLAY WS-T.
           STOP RUN.
