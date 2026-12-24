      *>--- conformance-case
      *> id: 2002-SR-13_16_21_2-1
      *> rules: [2002-SR-13.16.21.2-1]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.21.2 SR1 (FOREGROUND-COLOR clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR1: identifier-1 shall be described ... as an
      *> unsigned integer data item. The permitted form (PIC 9, unsigned
      *> integer) being accepted is the rule's portable effect; what the
      *> text leaves to the implementor, which this test does not show:
      *> B.3 item 1: "the screen section ... and the screen format of
      *> the DISPLAY statement are dependent on the functionality of the
      *> processor" leaves open whether and how a screen item is shown.
      *> The test's DISPLAY of unedited numeric FG-COL is also
      *> implementor-formed (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FGCOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FG-COL PIC 9 VALUE 4.
       01 FG-ED PIC Z.
       SCREEN SECTION.
       01 SCR.
           05 LINE 1 COLUMN 1 VALUE "HI"
              FOREGROUND-COLOR IS FG-COL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FG-COL TO FG-ED
           DISPLAY FG-ED
           MOVE 2 TO FG-COL
           ADD 1 TO FG-COL
           MOVE FG-COL TO FG-ED
           DISPLAY FG-ED
           STOP RUN.
