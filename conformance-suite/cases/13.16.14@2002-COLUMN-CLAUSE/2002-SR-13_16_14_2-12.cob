      *>--- conformance-case
      *> id: 2002-SR-13_16_14_2-12
      *> rules: [2002-SR-13.16.14.2-12]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.14.2 SR12 (COLUMN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: Format 1 (report-writer) admits only
      *> integer-1/integer-2; identifier-1 is only in Format 2
      *> (screen-item). SR12: identifier-1 ... elementary unsigned
      *> integer data item; what the text leaves to the implementor,
      *> which this test does not show: Identifier-1 exists only for
      *> screen items. B.3 item 1: 'the screen section, the screen
      *> format of the ACCEPT statement, and the screen format of the
      *> DISPLAY statement are dependent on the functionality of the
      *> processor' (WiseOwl COBOL's determination: docs/CONFORMANCE.md
      *> row 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-COL PIC 99 VALUE 7.
       SCREEN SECTION.
       01  SCR.
           05 LINE 1 COLUMN WS-COL VALUE "ABC".
           05 COLUMN PLUS WS-COL VALUE "DEF".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COLUMN IDENTIFIER ACCEPTED"
           STOP RUN.
