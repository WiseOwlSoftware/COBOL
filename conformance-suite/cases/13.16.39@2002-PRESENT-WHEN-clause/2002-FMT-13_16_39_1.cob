      *>--- conformance-case
      *> id: 2002-FMT-13_16_39_1
      *> rules: [2002-FMT-13.16.39.1, 2014-FMT-13.18.41.1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:13.16.39.1 (PRESENT WHEN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "PWRPT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-FLAG PIC 9 VALUE 0.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X(3) VALUE "AAA".
               05  COLUMN 5 PIC X(3) VALUE "BBB"
                   PRESENT WHEN WS-FLAG = 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE RFILE
           DISPLAY "OK"
           STOP RUN.
