      *>--- conformance-case
      *> id: pb5250-same-sort-area-report-file-control
      *> rules: [SR-12.4.6.4.3-5, 2014-SR-12.4.6.2-5,
      *>    2002-SR-12.3.6.2-5]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of pb5250-same-sort-area-report-file:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5250BK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5250BK.TXT".
           SELECT SRT-FILE ASSIGN TO "PB5250BK.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       SD  SRT-FILE.
       01  SRT-REC PIC X(80).
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  RPT-LINE TYPE IS DETAIL LINE NUMBER IS 1.
           05  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE RPT-LINE.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "PB5250BK OK".
           STOP RUN.
