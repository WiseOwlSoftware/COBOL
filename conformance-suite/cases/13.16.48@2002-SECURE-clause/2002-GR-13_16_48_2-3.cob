      *>--- conformance-case
      *> id: 2002-GR-13_16_48_2-3
      *> rules: [2002-GR-13.16.48.2-3]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.48.2 GR3 (SECURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR2: SECURE has an effect only during an ACCEPT
      *> referencing the screen item; this test runs no ACCEPT, and its
      *> DISPLAY of a screen item writes a terminal-dependent device
      *> form; what the text leaves to the implementor, which this test
      *> does not show: B.3 item 1: 'the screen section, the screen
      *> format of the ACCEPT statement, and the screen format of the
      *> DISPLAY statement are dependent on the functionality of the
      *> processor'. Screen output and keyed input are left open
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-PW PIC X(8) VALUE "SECRET01".
       SCREEN SECTION.
       01 PW-SCREEN.
          05 LINE 1 COLUMN 1 VALUE "PASSWORD:".
          05 LINE 1 COLUMN 11 PIC X(8) USING WS-PW SECURE.
       PROCEDURE DIVISION.
           DISPLAY WS-PW
           STOP RUN.
