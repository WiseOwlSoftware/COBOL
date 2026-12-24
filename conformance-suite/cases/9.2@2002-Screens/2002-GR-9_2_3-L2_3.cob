      *>--- conformance-case
      *> id: 2002-GR-9_2_3-L2_3
      *> rules: [2002-GR-9.2.3-L2.3]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:9.2.3 GRL2.3 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: GRL2.3:
      *> CRT status 8000/8001 is set only when 'The ACCEPT screen
      *> statement was unsuccessful'; the test runs no ACCEPT screen and
      *> DISPLAYs unedited numeric WS-ED; what the text leaves to the
      *> implementor, which this test does not show: B.3 item 1: 'The
      *> CURSOR and CRT STATUS clauses in the SPECIAL-NAMES paragraph,
      *> the screen section, the screen format of the ACCEPT statement
      *> ... are dependent on the functionality of the processor.'
      *> Whether ACCEPT of a screen sets 8000 is left to the processor
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CRT STATUS IS WS-CRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CRT PIC 9(4) VALUE 0.
       01 WS-ED PIC X(4).
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE WS-CRT TO WS-ED
           DISPLAY "CRT STATUS ITEM " WS-ED
           STOP RUN.
