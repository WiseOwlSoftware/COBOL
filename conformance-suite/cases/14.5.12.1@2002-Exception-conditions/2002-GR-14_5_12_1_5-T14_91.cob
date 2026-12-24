      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_91
      *> rules: [2002-GR-14.5.12.1.5-T14.91,
      *>    2014-GR-14.6.12.1.5-T14.102]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40, 2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 91 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-REPORT-VARYING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVARY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RVARY.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-HALF PIC 9V9 VALUE 0.5.
       REPORT SECTION.
       RD  R1.
       01  DL TYPE DETAIL.
           05  LINE PLUS 1.
               10  COLUMN PLUS 2 OCCURS 2 VARYING V-IX FROM WS-HALF BY 1
                   PIC 9 SOURCE V-IX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EXC-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-VARYING.
       EXC-PARA.
           DISPLAY "EC-REPORT-VARYING".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE R1.
           DISPLAY "START".
           GENERATE DL.
           DISPLAY "NOT REACHED".
           TERMINATE R1.
           CLOSE RPT-FILE.
           STOP RUN.
