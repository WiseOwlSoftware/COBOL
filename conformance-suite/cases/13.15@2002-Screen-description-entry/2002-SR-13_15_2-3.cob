      *>--- conformance-case
      *> id: 2002-SR-13_15_2-3
      *> rules: [2002-SR-13.15.2-3]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.15.2 SR3 (Screen description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR3 (group): 'Level-number shall be a number from
      *> 1 through 48.' The test's 48 entries are elementary, under SR5;
      *> and DISPLAY WS-B shows an unedited numeric item; what the text
      *> leaves to the implementor, which this test does not show: B.3:
      *> 'the screen section ... dependent on the functionality of the
      *> processor.' Whether a SCREEN SECTION is supported at all is
      *> left open, so only acceptance of a level-48 group screen entry
      *> can be shown (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRLVL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE SPACES.
       SCREEN SECTION.
       01 SCR-MAIN.
          48 SCR-GRP.
             49 SCR-LIT VALUE "NAME:" LINE 1 COLUMN 1.
             49 SCR-FLD PIC X(5) FROM WS-A LINE 1 COLUMN 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "HELLO" TO WS-A
           DISPLAY WS-A
           DISPLAY "LEVEL 48 GROUP ACCEPTED"
           STOP RUN.
