      *>--- conformance-case
      *> id: 2002-GR-13_7_3-p1
      *> rules: [2002-GR-13.7.3-p1, 2014-GR-13.8.3-p1,
      *>    2014-GR-13.4.4-p2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:13.7.3 p1 (Report section). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: RD
      *> gives a name to the report and defines its physical
      *> subdivisions; LINE NUMBER 5 places the detail on line 5 of page
      *> 1. The test DISPLAYs unedited numeric items WS-PC and WS-LC; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDTEST2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RDTEST2.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-PC PIC Z9.
       01  WS-LC PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 3
           LAST DETAIL 18.
       01  DL TYPE IS DETAIL LINE NUMBER IS 5.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DL
           MOVE PAGE-COUNTER OF RPT TO WS-PC
           MOVE LINE-COUNTER OF RPT TO WS-LC
           DISPLAY "PC=" WS-PC " LC=" WS-LC
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
