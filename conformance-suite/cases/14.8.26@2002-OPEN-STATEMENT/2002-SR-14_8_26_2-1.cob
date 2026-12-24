      *>--- conformance-case
      *> id: 2002-SR-14_8_26_2-1
      *> rules: [2002-SR-14.8.26.2-1]
      *> accept: [2002, 2014]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:14.8.26.2 SR1 (OPEN statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPENRPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT"
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT-1.
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       REPORT SECTION.
       RD  RPT-1.
       01  DET-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           DISPLAY "OPEN " WS-FS
           INITIATE RPT-1
           GENERATE DET-LINE
           TERMINATE RPT-1
           CLOSE RPT-FILE
           DISPLAY "CLOSE " WS-FS
           STOP RUN.
