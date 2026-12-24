      *>--- conformance-case
      *> id: 2002-GR-14_8_1_3-15
      *> rules: [2002-GR-14.8.1.3-15]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:14.8.1.3 GR15 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR15: LINE and COLUMN phrases give the position on
      *> the terminal display screen at which the screen record ... is
      *> to start; what the text leaves to the implementor, which this
      *> test does not show: B.3 item 1: the screen section and screen
      *> ACCEPT 'are dependent on the functionality of the processor',
      *> so where the record appears is not portable output. The test
      *> also DISPLAYs numeric items and breaks SR4 (VALUE-only group)
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCPOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LIN PIC 99 VALUE 5.
       01 WS-COL PIC 99 VALUE 10.
       01 WS-IN PIC X(5) VALUE SPACES.
       01 WS-FLAG PIC X VALUE "N".
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 PIC X(5) TO WS-IN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = "Y"
               ACCEPT SCR AT LINE WS-LIN COLUMN WS-COL
           END-IF
           DISPLAY "ACCEPTED"
           STOP RUN.
