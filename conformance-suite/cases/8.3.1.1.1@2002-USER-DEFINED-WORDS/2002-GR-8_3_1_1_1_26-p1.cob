      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_26-p1
      *> rules: [2002-GR-8.3.1.1.1.26-p1]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1.26 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: A screen-name identifies a screen description
      *> entry in the screen section. The output lines come from DISPLAY
      *> of a literal and an alphanumeric item, not from the screen;
      *> what the text leaves to the implementor, which this test does
      *> not show: B.3 item 1: 'the screen section, the screen format of
      *> the ACCEPT statement, and the screen format of the DISPLAY
      *> statement are dependent on the functionality of the processor'.
      *> Whether screens exist and what DISPLAY screen shows is left
      *> open (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SCRNAME.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-NAME PIC X(5) VALUE "ALPHA".
000600 SCREEN SECTION.
000700 01 MAIN-SCREEN.
000800    05 LINE 1 COLUMN 1 VALUE "NAME:".
000900    05 NAME-FIELD LINE 1 COLUMN 7 PIC X(5) USING WS-NAME.
001000 PROCEDURE DIVISION.
001100 MAIN-PARA.
001200     DISPLAY "SCREEN DEFINED"
001300     DISPLAY WS-NAME
001400     STOP RUN.
