      *>--- conformance-case
      *> id: 2002-SR-13_16_4_2-1
      *> rules: [2002-SR-13.16.4.2-1]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.4.2 SR1 (BACKGROUND-COLOR clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR1: identifier-1 shall be described in the
      *> working-storage section as an unsigned integer data item;
      *> BG-COLOR PIC 9 is permitted, and only acceptance can show it;
      *> what the text leaves to the implementor, which this test does
      *> not show: B.3 item 1: the screen section and the screen DISPLAY
      *> "are dependent on the functionality of the processor"; item 2
      *> leaves color rendition to the terminal. Whether a screen item
      *> compiles is open. The test also DISPLAYs unedited numeric
      *> BG-COLOR (WiseOwl COBOL's determination: docs/CONFORMANCE.md
      *> row 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BGCOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BG-COLOR       PIC 9 VALUE 4.
       SCREEN SECTION.
       01  SCR.
           05  LINE 1 COLUMN 1 VALUE "HELLO"
               BACKGROUND-COLOR IS BG-COLOR.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 2 TO BG-COLOR
           ADD 3 TO BG-COLOR
           IF BG-COLOR = 5
               DISPLAY "BG OK"
           ELSE
               DISPLAY "BG BAD"
           END-IF
           STOP RUN.
