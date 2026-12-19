      *>--- conformance-case
      *> id: 2002-GR-13_16_4_3-1
      *> rules: [2002-GR-13.16.4.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.4.3 GR1 (BACKGROUND-COLOR clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR1: when an ACCEPT or DISPLAY screen statement
      *> referencing the screen item is executed, identifier-1 content
      *> shall be in the range of 0 to 7; what the text leaves to the
      *> implementor, which this test does not show: B.3: 'the screen
      *> section, ... the screen format of the DISPLAY statement are
      *> dependent on the functionality of the processor'; colour
      *> rendition depends on the terminal. The screen output is the
      *> processor's, so only acceptance is portable (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BGCOLOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-BG     PIC 9 VALUE 0.
       01 WS-SHOW   PIC 9 VALUE 0.
       SCREEN SECTION.
       01 COLOR-SCREEN.
          05 LINE 1 COLUMN 1 VALUE "HELLO"
             BACKGROUND-COLOR IS WS-BG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 4 TO WS-BG
           IF WS-SHOW = 1
               DISPLAY COLOR-SCREEN
           END-IF
           IF WS-BG >= 0 AND WS-BG <= 7
               DISPLAY "BG IN RANGE"
           ELSE
               DISPLAY "BG OUT OF RANGE"
           END-IF
           STOP RUN.
