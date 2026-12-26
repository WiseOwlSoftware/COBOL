      *>--- conformance-case
      *> id: generate-a-control-footing-control
      *> rules: [1985-SR-XIII.4.3.3-1, 2002-SR-14.8.15.2-1,
      *>    2014-SR-14.9.15.2-1, SR-14.9.16.3-1]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of generate-a-control-footing: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1203GCFC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "m12rw.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9(3) SOURCE W-N.
       01  CF-A TYPE CF FINAL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "TOTAL".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
