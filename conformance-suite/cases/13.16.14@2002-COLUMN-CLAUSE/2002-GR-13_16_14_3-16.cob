      *>--- conformance-case
      *> id: 2002-GR-13_16_14_3-16
      *> rules: [2002-GR-13.16.14.3-16]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.14.3 GR16 (COLUMN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR16: "A setting of COLUMN 1 is assumed for screen
      *> descriptions that specify the LINE clause but omit the COLUMN
      *> clause." This governs only where a screen item appears on the
      *> terminal; what the text leaves to the implementor, which this
      *> test does not show: B.3 item 1: "the screen section ... and the
      *> screen format of the DISPLAY statement are dependent on the
      *> functionality of the processor". How and where DISPLAY SCR1
      *> shows TITLE (terminal, column) is the processor's (WiseOwl
      *> COBOL's determination: docs/CONFORMANCE.md row 2002-DOC-B.3-1);
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRCOL.
       DATA DIVISION.
       SCREEN SECTION.
       01 SCR1.
          05 LINE 1 VALUE "TITLE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SCREEN LINE WITHOUT COLUMN ACCEPTED"
           STOP RUN.
