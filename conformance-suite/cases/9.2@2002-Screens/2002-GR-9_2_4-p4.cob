      *>--- conformance-case
      *> id: 2002-GR-9_2_4-p4
      *> rules: [2002-GR-9.2.4-p4]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:9.2.4 p4 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: 9.2.4 p4:
      *> the cursor is initially positioned at the first elementary
      *> screen item with TO or USING, unless the CURSOR clause is
      *> specified, then as that clause specifies; what the text leaves
      *> to the implementor, which this test does not show: B.3 item 1:
      *> 'The CURSOR and CRT STATUS clauses in the SPECIAL-NAMES
      *> paragraph, the screen section, the screen format of the ACCEPT
      *> statement ... are dependent on the functionality of the
      *> processor.' Cursor placement during ACCEPT is interactive and
      *> leaves no portable trace in output (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURPOS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURSOR IS WS-CURSOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CURSOR PIC 9(6) VALUE 001007.
       01 WS-CUR-ED PIC Z(5)9.
       01 WS-NAME PIC X(10) VALUE SPACES.
       01 WS-AGE PIC X(3) VALUE "042".
       01 WS-RUN PIC 9 VALUE 0.
       01 RESULT-GAP PIC X(60) VALUE ALL "*".
       SCREEN SECTION.
       01 ENTRY-SCREEN.
          05 LINE 1 COLUMN 1 VALUE "NAME:".
          05 LINE 1 COLUMN 7 PIC X(10) TO WS-NAME.
          05 LINE 2 COLUMN 1 VALUE "AGE:".
          05 LINE 2 COLUMN 7 PIC X(3) USING WS-AGE.
       PROCEDURE DIVISION.
           IF WS-RUN = 1
               ACCEPT ENTRY-SCREEN
           END-IF
           MOVE WS-CURSOR TO WS-CUR-ED
           DISPLAY RESULT-GAP
           DISPLAY WS-CUR-ED
           DISPLAY RESULT-GAP
           DISPLAY WS-AGE
           STOP RUN.
