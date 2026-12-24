      *>--- conformance-case
      *> id: SR-13_18_54_3-1
      *> rules: [SR-13.18.54.3-1, 2014-FMT-13.18.54.1,
      *>    2014-SR-13.18.54.2-1]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.3 SR1 (SUM clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.54.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SUMRPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WA PIC 99.
       01  WB PIC 99.
       01  WT PIC 9(4).
       01  WT-E PIC ZZZ9.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 99 SOURCE WA.
           05 COLUMN 5 PIC 99 SOURCE WB.
       01  CF-FIN TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05 TOT COLUMN 1 PIC 9(4) SUM WA SUM WB.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-USE SECTION.
           USE BEFORE REPORTING CF-FIN.
       CF-PARA.
           MOVE TOT TO WT
           MOVE WT TO WT-E
           DISPLAY "TOTAL " WT-E.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 1 TO WA
           MOVE 10 TO WB
           GENERATE DL
           MOVE 2 TO WA
           MOVE 20 TO WB
           GENERATE DL
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
