      *>--- conformance-case
      *> id: FMT-13_18_46_2
      *> rules: [FMT-13.18.46.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.46.2 (REPORT clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTCLS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORTS ARE RPT-A RPT-B.
       WORKING-STORAGE SECTION.
       01  WS-CNT PIC 9.
       REPORT SECTION.
       RD  RPT-A.
       01  A-LINE TYPE DETAIL.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(5) VALUE "AAAAA".
       RD  RPT-B.
       01  B-LINE TYPE DETAIL.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(5) VALUE "BBBBB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT-A RPT-B
           GENERATE A-LINE
           GENERATE A-LINE
           GENERATE B-LINE
           MOVE LINE-COUNTER OF RPT-A TO WS-CNT
           DISPLAY "A " WS-CNT
           MOVE LINE-COUNTER OF RPT-B TO WS-CNT
           DISPLAY "B " WS-CNT
           TERMINATE RPT-A RPT-B
           CLOSE RPT-FILE
           STOP RUN.
