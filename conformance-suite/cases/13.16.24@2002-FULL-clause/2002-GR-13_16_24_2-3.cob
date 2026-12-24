      *>--- conformance-case
      *> id: 2002-GR-13_16_24_2-3
      *> rules: [2002-GR-13.16.24.2-3]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.24.2 GR3 (FULL clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> GR3: FULL rejects the normal termination key unless satisfied.
      *> Only an operator-terminated ACCEPT screen statement shows this;
      *> the test never ACCEPTs; what the text leaves to the
      *> implementor, which this test does not show: B.3 item 1: 'the
      *> screen section, the screen format of the ACCEPT statement ...
      *> are dependent on the functionality of the processor.' Whether
      *> FULL works, and whether operator keying exists, is the
      *> processor's (WiseOwl COBOL's determination: docs/CONFORMANCE.md
      *> row 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FULLTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "AB CD".
       01 WS-NUM  PIC 9(3) VALUE 123.
       01 WS-NUM-ED PIC ZZ9.
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 PIC X(5) USING WS-NAME FULL.
          05 LINE 2 COLUMN 1 PIC ZZ9 USING WS-NUM FULL.
       PROCEDURE DIVISION.
           MOVE WS-NUM TO WS-NUM-ED
           DISPLAY WS-NAME
           DISPLAY WS-NUM-ED
           STOP RUN.
