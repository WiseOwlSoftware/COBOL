      *>--- conformance-case
      *> id: 2002-GR-13_16_61_3-11
      *> rules: [2002-GR-13.16.61.3-11]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.3 GR11 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR11: literal-1 specifies the value of the screen
      *> item that is displayed on the screen when referenced by an
      *> ACCEPT screen or DISPLAY screen statement; what the text leaves
      *> to the implementor, which this test does not show: B.3 item 1:
      *> 'the screen section ... and the screen format of the DISPLAY
      *> statement are dependent on the functionality of the processor'.
      *> How and where the screen item appears (terminal control, device
      *> form) is left open, so the DISPLAYed output is not portable
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRVAL.
       DATA DIVISION.
       SCREEN SECTION.
       01 S-SCR.
          05 LINE 1 COLUMN 1 VALUE "HELLO SCREEN".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SCREEN ITEM WITH VALUE ACCEPTED"
           STOP RUN.
