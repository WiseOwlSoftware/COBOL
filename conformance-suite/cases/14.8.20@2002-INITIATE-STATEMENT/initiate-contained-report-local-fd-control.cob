      *>--- conformance-case
      *> id: initiate-contained-report-local-fd-control
      *> rules: [2002-SR-14.8.20.2-2, 2014-SR-14.9.20.2-2,
      *>    SR-14.9.21.3-2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> initiate-contained-report-local-fd:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITOUT-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "initout.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE IS GLOBAL
           REPORT IS RPT1.
       REPORT SECTION.
       RD  RPT1 IS GLOBAL
           PAGE LIMIT IS 10 LINES FIRST DETAIL 3.
       01  DET-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN NUMBER IS 1 PIC X(4) VALUE "BODY".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           CALL "INITIN".
           GENERATE DET-LINE.
           TERMINATE RPT1.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITIN.
       PROCEDURE DIVISION.
       INNER-PARA.
           INITIATE RPT1.
           EXIT PROGRAM.
       END PROGRAM INITIN.
       END PROGRAM INITOUT-C.
