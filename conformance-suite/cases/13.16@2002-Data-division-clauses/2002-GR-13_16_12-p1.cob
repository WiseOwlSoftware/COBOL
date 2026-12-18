      *>--- conformance-case
      *> id: 2002-GR-13_16_12-p1
      *> rules: [2002-GR-13.16.12-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.12 p1 (Data division clauses). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODECL2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORTS ARE RPT-A RPT-B.
       REPORT SECTION.
       RD  RPT-A
           CODE "A"
           PAGE LIMIT IS 20 LINES.
       01  DET-A TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "FIRST".
       RD  RPT-B
           CODE "B"
           PAGE LIMIT IS 20 LINES.
       01  DET-B TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(6) VALUE "SECOND".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT-A RPT-B
           GENERATE DET-A
           GENERATE DET-B
           TERMINATE RPT-A RPT-B
           CLOSE RPT-FILE
           DISPLAY "TWO REPORTS WRITTEN"
           STOP RUN.
