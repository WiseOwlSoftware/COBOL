      *>--- conformance-case
      *> id: 2002-GR-13_16_35_3-6
      *> rules: [2002-GR-13.16.35.3-6, 2014-GR-13.18.37.3-6,
      *>    2014-FMT-13.18.37.1, 2014-GR-8.4.2.15.3-2,
      *>    2002-GR-8.4.2.14.3-2, 2002-FMT-13.16.35.1]
      *> accept: [2002, 2014]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.35.3 GR6 (NEXT GROUP clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Suite rule: never DISPLAY an unedited numeric item. WS-PC PIC 9
      *> is DISPLAYed four times. GR6: "PAGE-COUNTER ... is set to 1 ...
      *> immediately after the page feed"; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGRESET.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPORT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPORT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-PC PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT 20 LINES
           HEADING 1
           FIRST DETAIL 2
           LAST DETAIL 18.
       01  D1 TYPE DETAIL
           LINE NUMBER PLUS 1
           NEXT GROUP NEXT PAGE WITH RESET.
           05  COLUMN 1 PIC X(2) VALUE "D1".
       01  D2 TYPE DETAIL
           LINE NUMBER PLUS 1
           NEXT GROUP NEXT PAGE.
           05  COLUMN 1 PIC X(2) VALUE "D2".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REPORT-FILE
           INITIATE RPT
           GENERATE D2
           MOVE PAGE-COUNTER TO WS-PC
           DISPLAY "PC " WS-PC
           GENERATE D2
           MOVE PAGE-COUNTER TO WS-PC
           DISPLAY "PC " WS-PC
           GENERATE D1
           MOVE PAGE-COUNTER TO WS-PC
           DISPLAY "PC " WS-PC
           GENERATE D2
           MOVE PAGE-COUNTER TO WS-PC
           DISPLAY "PC " WS-PC
           TERMINATE RPT
           CLOSE REPORT-FILE
           STOP RUN.
