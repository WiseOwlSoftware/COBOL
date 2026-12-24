      *>--- conformance-case
      *> id: 2002-GR-13_16_55_3-8
      *> rules: [2002-GR-13.16.55.3-8, 2014-GR-13.18.57.3-8]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:13.16.55.3 GR8 (TYPE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOWLIM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPFILE ASSIGN TO "REPOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPFILE
           REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-PAGES PIC 99.
       01  WS-PAGES-E PIC Z9.
       REPORT SECTION.
       RD  R1
           PAGE LIMIT IS 10 LINES
           HEADING 1
           FIRST DETAIL 3
           LAST DETAIL 5.
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC X(4) VALUE "ITEM".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REPFILE
           INITIATE R1
           GENERATE DL
           GENERATE DL
           GENERATE DL
           MOVE PAGE-COUNTER TO WS-PAGES
           MOVE WS-PAGES TO WS-PAGES-E
           DISPLAY WS-PAGES-E
           GENERATE DL
           MOVE PAGE-COUNTER TO WS-PAGES
           MOVE WS-PAGES TO WS-PAGES-E
           DISPLAY WS-PAGES-E
           TERMINATE R1
           CLOSE REPFILE
           STOP RUN.
