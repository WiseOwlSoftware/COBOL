      *>--- conformance-case
      *> id: 2002-SR-13_16_36_2-14
      *> rules: [2002-SR-13.16.36.2-14]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> SR13 of §2002:13.16.33.2 (LINE) and of §2002:13.16.14.2
      *> (COLUMN) forbid PLUS on the first elementary item of a
      *> screen record, so an item with an absolute LINE and COLUMN
      *> comes first.
      *> §2002:13.16.36.2 SR14 (OCCURS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR14: a LINE clause in an OCCURS screen entry
      *> shall include PLUS or MINUS unless the entry also has a COLUMN
      *> clause with PLUS or MINUS; both entries here conform; what the
      *> text leaves to the implementor, which this test does not show:
      *> B.3 item 1: 'the screen section ... dependent on the
      *> functionality of the processor' leaves screen support open.
      *> Only acceptance is portable. The original also DISPLAYs
      *> unedited numeric WS-EDIT PIC 9 (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
