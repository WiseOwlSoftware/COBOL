      *>--- conformance-case
      *> id: 2002-GR-13_16_36_3-5
      *> rules: [2002-GR-13.16.36.3-5]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> SR13 of §2002:13.16.33.2 (LINE) and of §2002:13.16.14.2
      *> (COLUMN) forbid PLUS on the first elementary item of a
      *> screen record, so an item with an absolute LINE and COLUMN
      *> comes first.
      *> §2002:13.16.36.3 GR5 (OCCURS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR5: during a DISPLAY screen or ACCEPT screen
      *> statement data values for corresponding table elements are
      *> moved from the data table element to the screen table element
      *> or back; what the text leaves to the implementor, which this
      *> test does not show: B.3 item 1: the screen section and the
      *> screen formats of ACCEPT and DISPLAY 'are dependent on the
      *> functionality of the processor'. The rule's effect shows only
      *> on the terminal or through keyboard input. No screen is
      *> displayed or accepted here: the expected lines show only
      *> untouched items, and the test that the entries are
      *> accepted (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCSCR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TAB.
          05 WS-EL PIC X(3) OCCURS 3 TIMES.
       01 WS-IN.
          05 WS-I  PIC X(3) OCCURS 3 TIMES.
       SCREEN SECTION.
       01 SCR.
          05 LINE 1.
             10 COLUMN 1 VALUE "H".
             10 SCR-EL PIC X(3) OCCURS 3 TIMES
                COLUMN PLUS 1 FROM WS-EL.
       01 SCR2.
          05 LINE 2.
             10 COLUMN 1 VALUE "I".
             10 SCR-I PIC X(3) OCCURS 3 TIMES
                COLUMN PLUS 1 TO WS-I.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO WS-EL(1)
           MOVE "DEF" TO WS-EL(2)
           MOVE "GHI" TO WS-EL(3)
           MOVE "XXX" TO WS-I(1)
           MOVE "YYY" TO WS-I(2)
           MOVE "ZZZ" TO WS-I(3)
           DISPLAY WS-EL(1) WS-EL(2) WS-EL(3)
           DISPLAY WS-I(1) WS-I(2) WS-I(3)
           STOP RUN.
