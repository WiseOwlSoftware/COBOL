      *>--- conformance-case
      *> id: 2002-GR-13_16_15_3-5
      *> rules: [2002-GR-13.16.15.3-5, 2014-GR-13.18.16.3-5]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:13.16.15.3 GR5 (CONTROL clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TERMCF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC X(3) VALUE "AAA".
       REPORT SECTION.
       RD  RPT CONTROL IS WS-KEY.
       01  DETAIL-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC X(3) SOURCE WS-KEY.
       01  CF-LINE TYPE IS CONTROL FOOTING WS-KEY
           LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC X(3) SOURCE WS-KEY.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-SEC SECTION.
           USE BEFORE REPORTING CF-LINE.
       CF-PARA.
           DISPLAY "CF " WS-KEY.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DETAIL-LINE
           MOVE "BBB" TO WS-KEY
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
