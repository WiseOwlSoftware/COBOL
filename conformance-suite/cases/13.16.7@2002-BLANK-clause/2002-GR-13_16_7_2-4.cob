      *>--- conformance-case
      *> id: 2002-GR-13_16_7_2-4
      *> rules: [2002-GR-13.16.7.2-4]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.7.2 GR4 (BLANK clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> GR4: BLANK SCREEN with FOREGROUND-COLOR 'establishes the
      *> default foreground color'; this shows only on a terminal
      *> screen, never in DISPLAY output; what the text leaves to the
      *> implementor, which this test does not show: B.3: 'the screen
      *> section... are dependent on the functionality of the
      *> processor'; the 'rendition of... FOREGROUND-COLOR... is
      *> dependent upon a terminal device capable of supporting them'.
      *> The colour shown is open (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-2); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLNKFG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FG PIC 9 VALUE 4.
       SCREEN SECTION.
       01 SCR-ONE BLANK SCREEN FOREGROUND-COLOR 2.
          05 LINE 1 COLUMN 1 VALUE "GREEN DEFAULT".
       01 SCR-TWO.
          05 SCR-TWO-GRP BLANK SCREEN FOREGROUND-COLOR WS-FG.
             10 LINE 2 COLUMN 1 VALUE "RED DEFAULT".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BLANK SCREEN FOREGROUND-COLOR ACCEPTED"
           STOP RUN.
