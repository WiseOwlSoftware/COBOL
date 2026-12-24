      *>--- conformance-case
      *> id: 2002-FMT-13_12_1
      *> rules: [2002-FMT-13.12.1, 2014-FMT-13.14.1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:13.12.1 (Report description entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDFMT2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RDF1".
           SELECT F2 ASSIGN TO "RDF2".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 REPORT IS R1.
       FD  F2 REPORTS ARE R2.
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC X(3) VALUE "AAA".
       01  WS-CODE PIC X(2) VALUE "B2".
       REPORT SECTION.
       RD  R1 IS GLOBAL
           CODE IS "A1"
           CONTROL IS WS-KEY
           PAGE LIMIT IS 30
           HEADING 1
           FIRST DETAIL IS 3
           LAST CONTROL HEADING IS 10
           LAST DETAIL IS 25
           FOOTING IS 28.
       01  D1 TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(3) SOURCE WS-KEY.
       RD  R2
           CODE IS WS-CODE
           CONTROLS ARE FINAL
           PAGE LIMITS ARE 40 LINES 72 COLS.
       01  D2 TYPE DE LINE PLUS 1.
           05  COLUMN 1 PIC X(3) SOURCE WS-KEY.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2
           INITIATE R1 R2
           GENERATE D1
           GENERATE D2
           TERMINATE R1 R2
           CLOSE F1 F2
           DISPLAY "RD FORMS OK"
           STOP RUN.
