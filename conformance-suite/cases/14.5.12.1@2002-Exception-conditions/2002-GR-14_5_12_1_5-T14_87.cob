      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_87
      *> rules: [2002-GR-14.5.12.1.5-T14.87, 2014-GR-14.6.12.1.5-T14.98]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40, 2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 87 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-REPORT-NOT-TERMINATED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECRNT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "ECRNT.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE IS DETAIL.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           INITIATE RPT
           GENERATE DL
           CLOSE RFILE
           IF FUNCTION EXCEPTION-STATUS = "EC-REPORT-NOT-TERMINATED"
               DISPLAY "RAISED"
           ELSE
               DISPLAY "NOT RAISED"
           END-IF
           STOP RUN.
