      *>--- conformance-case
      *> id: r85-usage-source-without-column-control
      *> rules: [1985-SR-XIII.3.9.3-8]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of r85-usage-source-without-column: the same entry
      *> without the USAGE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85USRCC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85USRCC.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC 9 VALUE 5.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           02  PIC 9 SOURCE W-N.
           02  COLUMN 3 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
