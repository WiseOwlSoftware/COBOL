      *>--- conformance-case
      *> id: 2002-SR-13_7_3-p2
      *> rules: [2002-SR-13.7.3-p2, 2014-DOC-A.4.10-25,
      *>    2014-GR-14.6.12.1.5-T14.91, 2014-SR-13.8.3-p2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.7.3 p2 (Report section). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-REPORT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTSTATE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTSTATE.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1.
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN NUMBER IS 1 PIC 9 SOURCE IS WS-N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D0 SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT.
       D0-P.
           DISPLAY "EXC " FUNCTION EXCEPTION-STATUS.
       D1 SECTION.
           USE BEFORE REPORTING DL.
       D1-P.
           DISPLAY "DETAIL " WS-N.
       END DECLARATIVES.
       MAIN-S SECTION.
       M-P.
           OPEN OUTPUT RPT-FILE
           INITIATE R1
           MOVE 1 TO WS-N
           GENERATE DL
           TERMINATE R1
           INITIATE R1
           MOVE 2 TO WS-N
           GENERATE DL
           TERMINATE R1
           DISPLAY "INACTIVE NOW"
           MOVE 3 TO WS-N
           GENERATE DL
           DISPLAY "NOT REACHED"
           CLOSE RPT-FILE
           STOP RUN.
