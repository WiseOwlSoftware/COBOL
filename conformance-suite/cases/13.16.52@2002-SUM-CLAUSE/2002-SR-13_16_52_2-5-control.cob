      *>--- conformance-case
      *> id: 2002-SR-13_16_52_2-5-control
      *> rules: [2002-SR-13.16.52.2-5, 2014-SR-13.18.54.2-6,
      *>    SR-13.18.54.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-13_16_52_2-5: the same program without
      *> the violation. The expression names two items of the
      *> working-storage section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMEXPC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SUMEXPC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 9(3) VALUE 5.
       01  WS-B PIC 9(3) VALUE 7.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DET-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  DET-A COLUMN 1 PIC 9(3) SOURCE WS-A.
       01  TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
<<         05  COLUMN 1 PIC 9(5) SUM WS-A + WS-B.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "OK"
           STOP RUN.
