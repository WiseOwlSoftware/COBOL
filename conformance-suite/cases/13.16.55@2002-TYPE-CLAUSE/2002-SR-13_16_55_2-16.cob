      *>--- conformance-case
      *> id: 2002-SR-13_16_55_2-16
      *> rules: [2002-SR-13.16.55.2-16]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR16 (TYPE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> SR16: no GENERATE data-name, so no DETAIL is needed. FINAL
      *> footing prints only at TERMINATE (GR6e2). But the test DISPLAYs
      *> WS-COUNT, an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NODETAIL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-COUNT PIC 9 VALUE 0.
       01  WS-EDIT  PIC Z9.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL
           PAGE LIMIT IS 60 LINES.
       01  FINAL-FOOT TYPE IS CONTROL FOOTING FINAL.
           05  LINE NUMBER IS 2.
               10  COLUMN NUMBER IS 1 PIC X(5) VALUE "TOTAL".
       PROCEDURE DIVISION.
       DECLARATIVES.
       FOOT-SEC SECTION.
           USE BEFORE REPORTING FINAL-FOOT.
       FOOT-PARA.
           ADD 1 TO WS-COUNT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE RPT
           GENERATE RPT
           MOVE WS-COUNT TO WS-EDIT
           DISPLAY "COUNT BEFORE" WS-EDIT
           TERMINATE RPT
           MOVE WS-COUNT TO WS-EDIT
           DISPLAY "COUNT AFTER" WS-EDIT
           CLOSE RPT-FILE
           STOP RUN.
