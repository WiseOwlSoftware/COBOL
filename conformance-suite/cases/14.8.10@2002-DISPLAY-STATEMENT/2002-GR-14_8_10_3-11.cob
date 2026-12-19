      *>--- conformance-case
      *> id: 2002-GR-14_8_10_3-11
      *> rules: [2002-GR-14.8.10.3-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10.3 GR11 (DISPLAY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR11: Column and line number positions are
      *> specified in terms of alphanumeric character positions — this
      *> governs only where screen items appear on the terminal display;
      *> what the text leaves to the implementor, which this test does
      *> not show: B.3 item 1: 'the screen section, ... and the screen
      *> format of the DISPLAY statement are dependent on the
      *> functionality of the processor'. What DISPLAY SCR puts on the
      *> device, and how standard output looks, is the processor's
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLPOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TXT            PIC X(2) VALUE "AB".
       SCREEN SECTION.
       01  SCR.
           05  LINE 1 COLUMN 3 PIC X(2) FROM TXT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF TXT = "ZZ"
               DISPLAY SCR
           END-IF
           DISPLAY "DONE"
           STOP RUN.
