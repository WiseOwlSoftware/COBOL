      *>--- conformance-case
      *> id: report-sign-clause-on-a-group-entry-85-control
      *> rules: [1985-SR-XIII.3.17.3-1]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of report-sign-clause-on-a-group-entry-85: the
      *> same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1203SGRC.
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
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC S9(3) SIGN LEADING SEPARATE SOURCE W-N.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
