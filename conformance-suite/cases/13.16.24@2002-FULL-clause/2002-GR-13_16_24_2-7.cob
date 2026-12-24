      *>--- conformance-case
      *> id: 2002-GR-13_16_24_2-7
      *> rules: [2002-GR-13.16.24.2-7]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.24.2 GR7 (FULL clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> GR7: The FULL clause is ignored for a field that is not an
      *> input field. It works only through an ACCEPT screen statement;
      *> the test also DISPLAYs unedited numeric WS-E; what the text
      *> leaves to the implementor, which this test does not show: B.3
      *> item 1: 'the screen section, the screen format of the ACCEPT
      *> statement ... are dependent on the functionality of the
      *> processor.' Whether FULL is ignored is seen only in a terminal
      *> ACCEPT, which is not portable (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FULLOUT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-B PIC 9(3) VALUE 42.
       01 WS-E PIC ZZ9.
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 PIC X(5) FROM WS-A FULL.
          05 LINE 2 COLUMN 1 PIC 9(3) FROM WS-B FULL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "WORLD" TO WS-A
           ADD 1 TO WS-B
           MOVE WS-B TO WS-E
           DISPLAY WS-A
           DISPLAY WS-E
           DISPLAY "FULL IGNORED"
           STOP RUN.
