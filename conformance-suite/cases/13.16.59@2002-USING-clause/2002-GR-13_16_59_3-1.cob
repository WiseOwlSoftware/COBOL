      *>--- conformance-case
      *> id: 2002-GR-13_16_59_3-1
      *> rules: [2002-GR-13.16.59.3-1]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.59.3 GR1 (USING clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR1: Specifying the USING clause is equivalent to
      *> specifying both the TO and FROM clauses, each specifying the
      *> same identifier; what the text leaves to the implementor, which
      *> this test does not show: B.3 item 1: 'the screen section, ...
      *> and the screen format of the DISPLAY statement are dependent on
      *> the functionality of the processor'. How a screen DISPLAY
      *> appears on the device is left open, so what USING sends to the
      *> screen cannot be shown portably (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * USING CLAUSE ACCEPTED; SCREEN NOT DISPLAYED (13.16.59)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USINGSC2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NAME             PIC X(5) VALUE SPACES.
       SCREEN SECTION.
       01  SCR-MAIN.
           05  SCR-NAME  LINE 1 COLUMN 1  PIC X(5) USING WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "HELLO" TO WS-NAME
           DISPLAY WS-NAME
           STOP RUN.
