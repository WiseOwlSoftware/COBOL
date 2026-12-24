      *>--- conformance-case
      *> id: 2002-SR-13_16_36_2-14
      *> rules: [2002-SR-13.16.36.2-14]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.36.2 SR14: "If a screen description entry that
      *> includes the OCCURS clause also contains the LINE clause, then
      *> the LINE clause shall include the PLUS or MINUS phrase, unless
      *> the screen description entry also includes a COLUMN clause
      *> with a PLUS or MINUS phrase." The legal side: one entry has
      *> OCCURS with LINE PLUS, the other OCCURS with LINE 10 and
      *> COLUMN PLUS, which the last condition of the rule allows. The
      *> test 2002-SR-13_16_36_2-14-2 holds the refusal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCSCR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       01 WS-EDIT  PIC Z9.
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 VALUE "H".
          05 SCR-ROW OCCURS 3 TIMES LINE PLUS 1 COLUMN 5
             VALUE "*".
          05 SCR-COL OCCURS 2 TIMES LINE 10 COLUMN PLUS 2
             VALUE "#".
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 3 TO WS-COUNT.
           MOVE WS-COUNT TO WS-EDIT.
           DISPLAY "OCCURS LINE PLUS ACCEPTED".
           DISPLAY "COUNT" WS-EDIT.
           STOP RUN.
