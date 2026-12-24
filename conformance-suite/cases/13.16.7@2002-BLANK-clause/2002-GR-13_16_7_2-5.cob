      *>--- conformance-case
      *> id: 2002-GR-13_16_7_2-5
      *> rules: [2002-GR-13.16.7.2-5]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.7.2 GR5 (BLANK clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> GR5: "The BLANK clause is ignored during all phases of the
      *> execution of an ACCEPT screen statement." The effect exists
      *> only on a screen during ACCEPT S1; what the text leaves to the
      *> implementor, which this test does not show: B.3 item 1: "the
      *> screen section, the screen format of the ACCEPT statement ...
      *> are dependent on the functionality of the processor." Whether
      *> and how the screen is drawn and read is left open, so only
      *> acceptance is portable (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLANKACC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-IN     PIC X(5) VALUE SPACES.
       01  WS-FLAG   PIC 9 VALUE 0.
       SCREEN SECTION.
       01  S1 BLANK SCREEN.
           05  LINE 1 COLUMN 1 VALUE "NAME:".
           05  LINE 1 COLUMN 7 PIC X(5) TO WS-IN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = 1
               ACCEPT S1
           END-IF
           DISPLAY "END"
           STOP RUN.
