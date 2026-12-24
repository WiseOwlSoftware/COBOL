      *>--- conformance-case
      *> id: 2002-SR-13_16_31_2-6
      *> rules: [2002-SR-13.16.31.2-6]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.31.2 SR6 (Level-number). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: 13.16.31.2 SR6: Screen description entries shall
      *> have level-numbers 1 through 49. The test also DISPLAYs WS-NUM,
      *> an unedited numeric item, which breaks the suite's portability
      *> rules; what the text leaves to the implementor, which this test
      *> does not show: B.3 item 1: 'the screen section ... the screen
      *> format of the DISPLAY statement are dependent on the
      *> functionality of the processor.' Whether a processor supports
      *> the screen section at all is left open, so only acceptance of
      *> levels 1 to 49 can be shown (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRLVL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NUM PIC 99 VALUE 42.
       SCREEN SECTION.
       1   MAIN-SCREEN.
           05  SCR-GRP.
               49  LINE 1 COLUMN 1 VALUE "HELLO".
               49  SCR-NUM LINE 2 COLUMN 1 PIC 99 FROM WS-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SCREEN LEVELS 1 TO 49 OK"
           STOP RUN.
