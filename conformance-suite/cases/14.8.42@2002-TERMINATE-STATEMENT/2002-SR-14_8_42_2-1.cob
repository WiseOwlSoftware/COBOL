      *>--- conformance-case
      *> id: 2002-SR-14_8_42_2-1
      *> rules: [2002-SR-14.8.42.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.42.2 SR1 (TERMINATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TERMRPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "TERMRPT.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS SALES-REPORT.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  SALES-REPORT
           PAGE LIMIT IS 20 LINES.
       01  DETAIL-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE SALES-REPORT
           GENERATE DETAIL-LINE
           TERMINATE SALES-REPORT
           CLOSE RPT-FILE
           DISPLAY "TERMINATE OK"
           STOP RUN.
