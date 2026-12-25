      *>--- conformance-case
      *> id: 2002-SR-13_16_37_2-1
      *> rules: [2002-SR-13.16.37.2-1, 2014-FMT-13.14.1,
      *>    GR-13.18.57.4-8, 2014-GR-13.18.57.3-8,
      *>    2002-GR-13.16.55.3-8]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.37.2 SR1 (PAGE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: Rule
      *> makes FIRST DE, LAST CH, LAST DE synonyms; DE/CH placement
      *> holds LC 15, PC 1, but WS-LC/WS-PC PIC 99 are unedited
      *> numerics, DISPLAYed against the suite rule; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.57.4 GR8 d): "The lower limit for a control heading
      *> is the line given by the LAST CONTROL HEADING integer." The
      *> heading is on that line, 10, and the detail on the line of the
      *> LAST DETAIL integer (GR8 e).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAGEABBR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT1.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC Z9.
       01  WS-PC PIC Z9.
       REPORT SECTION.
       RD  RPT1
           CONTROL IS FINAL
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DE 5
           LAST CH 10
           LAST DE 15
           FOOTING 18.
       01  TYPE CONTROL HEADING FINAL LINE NUMBER IS 10.
           05 COLUMN 1 PIC X(6) VALUE "HEADER".
       01  DL TYPE DETAIL LINE NUMBER IS 15.
           05 COLUMN 1 PIC X(6) VALUE "DETAIL".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT1
           GENERATE DL
           MOVE LINE-COUNTER OF RPT1 TO WS-LC
           MOVE PAGE-COUNTER OF RPT1 TO WS-PC
           DISPLAY "LC=" WS-LC
           DISPLAY "PC=" WS-PC
           TERMINATE RPT1
           CLOSE RPT-FILE
           STOP RUN.
