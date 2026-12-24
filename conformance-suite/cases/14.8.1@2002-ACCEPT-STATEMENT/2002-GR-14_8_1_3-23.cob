      *>--- conformance-case
      *> id: 2002-GR-14_8_1_3-23
      *> rules: [2002-GR-14.8.1.3-23]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:14.8.1.3 GR23 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR23: the CURSOR data item "shall be updated to
      *> give the line and column position of the cursor when the ACCEPT
      *> terminates"; what the text leaves to the implementor, which
      *> this test does not show: B.3 item 1: the CURSOR clause, the
      *> screen section and the screen ACCEPT "are dependent on the
      *> functionality of the processor". The cursor position at
      *> termination depends on operator keystrokes and the terminal
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURSOR IS CUR-POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CUR-POS.
          05 CUR-LINE PIC 99 VALUE 0.
          05 CUR-COL  PIC 99 VALUE 0.
       01 WS-IN PIC X(5) VALUE SPACES.
       01 WS-FLAG PIC X VALUE "N".
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 PIC X(5) USING WS-IN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = "Y"
             ACCEPT SCR
               ON EXCEPTION
                 CONTINUE
               NOT ON EXCEPTION
                 CONTINUE
             END-ACCEPT
           END-IF
           DISPLAY "ACCEPTED"
           STOP RUN.
