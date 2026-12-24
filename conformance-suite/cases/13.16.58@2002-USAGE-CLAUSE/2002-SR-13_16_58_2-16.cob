      *>--- conformance-case
      *> id: 2002-SR-13_16_58_2-16
      *> rules: [2002-SR-13.16.58.2-16]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.2 SR16 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR16: In a screen description entry, only DISPLAY
      *> or NATIONAL may be specified. The permitted USAGE DISPLAY in
      *> screen entries only has to be accepted; nothing is displayed
      *> through it; what the text leaves to the implementor, which this
      *> test does not show: B.3 item 1: 'the screen section ... are
      *> dependent on the functionality of the processor'. Whether the
      *> screen section, where SR16 applies, is supported is the
      *> processor's. The test also DISPLAYs unedited numeric WS-N
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRUSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-N PIC 9(3) VALUE 42.
       01 WS-E PIC ZZ9.
       SCREEN SECTION.
       01 SCR-1.
          05 LINE 1 COLUMN 1 PIC X(5) USAGE DISPLAY FROM WS-A.
          05 LINE 2 COLUMN 1 PIC 9(3) USAGE IS DISPLAY FROM WS-N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-A
           MOVE WS-N TO WS-E
           DISPLAY WS-E
           STOP RUN.
