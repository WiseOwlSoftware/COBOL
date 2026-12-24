      *>--- conformance-case
      *> id: 2002-GR-14_8_1_3-14
      *> rules: [2002-GR-14.8.1.3-14]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:14.8.1.3 GR14 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR14: "Any conversion of data required between the
      *> hardware device and the data items referenced in screen-name-1
      *> is defined by the implementor."; what the text leaves to the
      *> implementor, which this test does not show: GR14 leaves to the
      *> implementor every conversion between the terminal and the
      *> screen-name-1 items. B.3 item 1 makes the screen section and
      *> the screen ACCEPT processor-dependent. No portable output can
      *> show the rule; the test also DISPLAYs unedited numeric WS-NUM
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCSCR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(3) VALUE 123.
       01 WS-ED PIC ZZ9.
       01 WS-FLAG PIC X VALUE "N".
       SCREEN SECTION.
       01 SCR-IN.
          05 LINE 1 COLUMN 1 VALUE "NUM:".
          05 LINE 1 COLUMN 6 PIC 9(3) USING WS-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = "Y"
              ACCEPT SCR-IN
           END-IF
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           DISPLAY "DONE"
           STOP RUN.
