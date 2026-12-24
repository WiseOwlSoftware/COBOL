      *>--- conformance-case
      *> id: 2002-GR-13_16_46_2-2
      *> rules: [2002-GR-13.16.46.2-2]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.46.2 GR2 (REVERSE-VIDEO clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR2: the item 'will be shown with the foreground
      *> and background colors being exchanged' on ACCEPT/DISPLAY
      *> screen; the effect is visible only on a terminal; what the text
      *> leaves to the implementor, which this test does not show: B.3
      *> item 2 makes the rendition of REVERSE-VIDEO depend 'upon a
      *> terminal device capable of supporting' it; B.3 item 1 makes the
      *> screen section processor-dependent. Only acceptance of the form
      *> is portable (WiseOwl COBOL's determination: docs/CONFORMANCE.md
      *> row 2002-DOC-B.3-2); by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TXT PIC X(5) VALUE "WORLD".
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 VALUE "HELLO" REVERSE-VIDEO.
          05 LINE 2 COLUMN 1 PIC X(5) FROM WS-TXT REVERSE-VIDEO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "TXT=" WS-TXT
           STOP RUN.
