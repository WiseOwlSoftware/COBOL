      *>--- conformance-case
      *> id: 2002-GR-14_8_10_3-14
      *> rules: [2002-GR-14.8.10.3-14]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10.3 GR14 (DISPLAY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR14: If the LINE phrase is not specified, the
      *> screen record starts on line 1. Where it lands is visible only
      *> on the terminal, not in the DISPLAY output lines; what the text
      *> leaves to the implementor, which this test does not show: B.3
      *> item 1: the screen section and the screen format of DISPLAY are
      *> dependent on the functionality of the processor. How, or
      *> whether, a screen record appears in captured output is left
      *> open, so line 1 can't be portably shown (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR14TST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC 9 VALUE 0.
       SCREEN SECTION.
       01 SCR-REC.
          05 LINE 1 COLUMN 1 VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = 1
               DISPLAY SCR-REC AT COLUMN 1
           END-IF.
           DISPLAY "SCREEN DISPLAY WITHOUT LINE ACCEPTED".
           STOP RUN.
