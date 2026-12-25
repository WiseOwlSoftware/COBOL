      *>--- conformance-case
      *> id: 1985-SR-XIII_3_9_3-3-control
      *> rules: [1985-SR-XIII.3.9.3-3, 2014-SR-13.15.2-3,
      *>    2014-SR-13.18.33.2-4]
      *> accept: [85, 2014]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-XIII_3_9_3-3: the same program with
      *> level 49, the last number of the range. It compiles, writes
      *> its report and says so.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGLVLC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RGLVLC.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE IS DETAIL.
           05  LINE PLUS 1.
               49  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           STOP RUN.
