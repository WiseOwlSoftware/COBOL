      *>--- conformance-case
      *> id: 2002-SR-13_16_36_2-14
      *> rules: [2002-SR-13.16.36.2-14]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR14 (OCCURS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCSCR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       SCREEN SECTION.
       01 SCR.
          05 SCR-ROW OCCURS 3 TIMES LINE PLUS 1 COLUMN 5
             VALUE "*".
          05 SCR-COL OCCURS 2 TIMES LINE 10 COLUMN PLUS 2
             VALUE "#".
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 3 TO WS-COUNT.
           DISPLAY "OCCURS LINE PLUS ACCEPTED".
           DISPLAY "COUNT " WS-COUNT.
           STOP RUN.
