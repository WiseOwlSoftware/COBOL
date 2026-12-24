      *>--- conformance-case
      *> id: 2002-GR-13_16_7_2-1
      *> rules: [2002-GR-13.16.7.2-1]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.7.2 GR1 (BLANK clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> GR1: BLANK LINE clears the line 'during the execution of a
      *> DISPLAY screen statement' - its effect appears only on the
      *> screen device, never in DISPLAYed output lines; what the text
      *> leaves to the implementor, which this test does not show: B.3
      *> item 1: 'the screen section, ... and the screen format of the
      *> DISPLAY statement are dependent on the functionality of the
      *> processor'. Whether and how a cleared line shows is left to the
      *> processor and terminal (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLNKLN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X     PIC X(5) VALUE "ABCDE".
       SCREEN SECTION.
       01 SCR.
          05 LINE 3 COLUMN 1 BLANK LINE VALUE "HELLO".
          05 LINE 4 COLUMN 1 BLANK LINE PIC X(5) FROM WS-X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BLANK LINE OK"
           STOP RUN.
