      *>--- conformance-case
      *> id: 2002-GR-9_2_6-p1
      *> rules: [2002-GR-9.2.6-p1]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:9.2.6 p1 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: 9.2.6:
      *> the operator moves the cursor between screen items and keyed
      *> data is assigned to the current screen item; no keystroke is
      *> ever made in a batch run, and DISPLAY WS-B shows an unedited
      *> numeric; what the text leaves to the implementor, which this
      *> test does not show: B.3 item 1: 'the screen section, the screen
      *> format of the ACCEPT statement ... are dependent on the
      *> functionality of the processor'. Whether screen I-O, and so
      *> cursor movement, exists at all is left open (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "ABC".
       01 WS-B PIC 9(2) VALUE 42.
       01 WS-E PIC -(5)9.
       SCREEN SECTION.
       01 SCR-IN.
          05 LINE 1 COLUMN 1 PIC X(3) USING WS-A.
          05 LINE 1 COLUMN 5 PIC 9(2) USING WS-B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE WS-B TO WS-E
           DISPLAY WS-A
           DISPLAY WS-E
           STOP RUN.
