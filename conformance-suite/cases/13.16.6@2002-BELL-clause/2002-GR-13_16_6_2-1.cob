      *>--- conformance-case
      *> id: 2002-GR-13_16_6_2-1
      *> rules: [2002-GR-13.16.6.2-1]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.6.2 GR1 (BELL clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> GR1: the audio tone sounds once at the start of the DISPLAY
      *> screen statement. No DISPLAY output can show a tone, and the
      *> test DISPLAYs unedited numeric WS-COUNT; what the text leaves
      *> to the implementor, which this test does not show: B.3: the
      *> rendition of BELL 'is dependent upon a terminal device capable
      *> of supporting them', and the screen section and screen DISPLAY
      *> 'are dependent on the functionality of the processor'. Whether
      *> a tone sounds is left open (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-2); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BELLTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-MSG          PIC X(5) VALUE "HELLO".
       SCREEN SECTION.
       01  BELL-SCREEN.
           05  LINE 1 COLUMN 1 VALUE "FIRST" BELL.
           05  LINE 2 COLUMN 1 VALUE "SECOND" BELL.
           05  LINE 3 COLUMN 1 PIC X(5) FROM WS-MSG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BELL CLAUSE ACCEPTED"
           STOP RUN.
