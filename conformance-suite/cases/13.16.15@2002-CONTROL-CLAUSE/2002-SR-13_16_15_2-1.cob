      *>--- conformance-case
      *> id: 2002-SR-13_16_15_2-1
      *> rules: [2002-SR-13.16.15.2-1, 2014-SR-13.18.16.2-1,
      *>    2014-SR-13.18.16.2-2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:13.16.15.2 SR1 (CONTROL clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: the program DISPLAYs DEPT-TOTAL, an unedited
      *> numeric sum counter (PIC 999), whose device form is the
      *> implementor's; it must be MOVEd to a numeric-edited item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLSYN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS SALES-RPT.
       WORKING-STORAGE SECTION.
       01  WS-DEPT PIC X.
       01  WS-AMT  PIC 99.
       01  WS-ED   PIC ZZ9.
       REPORT SECTION.
       RD  SALES-RPT
           CONTROLS ARE WS-DEPT.
       01  DETAIL-LINE TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X SOURCE WS-DEPT.
           05 COLUMN 5 PIC 99 SOURCE WS-AMT.
       01  DEPT-FOOT TYPE CONTROL FOOTING WS-DEPT LINE PLUS 1.
           05 DEPT-TOTAL COLUMN 1 PIC 999 SUM WS-AMT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DF-SEC SECTION.
           USE BEFORE REPORTING DEPT-FOOT.
       DF-PARA.
           MOVE DEPT-TOTAL TO WS-ED
           DISPLAY "TOTAL " WS-ED.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE SALES-RPT
           MOVE "A" TO WS-DEPT
           MOVE 10 TO WS-AMT
           GENERATE DETAIL-LINE
           MOVE 20 TO WS-AMT
           GENERATE DETAIL-LINE
           MOVE "B" TO WS-DEPT
           MOVE 5 TO WS-AMT
           GENERATE DETAIL-LINE
           TERMINATE SALES-RPT
           CLOSE RPT-FILE
           STOP RUN.
