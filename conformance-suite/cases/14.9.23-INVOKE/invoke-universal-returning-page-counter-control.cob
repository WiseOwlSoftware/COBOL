      *>--- conformance-case
      *> id: invoke-universal-returning-page-counter-control
      *> rules: [2002-SR-14.8.22.2-11, 2014-SR-14.9.22.2-11,
      *>    SR-14.9.23.3-11]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> invoke-universal-returning-page-counter:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IVUPCR-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "ivupcr.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPTF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 N PIC 9(4) VALUE 1.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 9(4) SOURCE N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF U NOT = NULL
               INVOKE U "M" RETURNING N
           END-IF.
           DISPLAY "DONE".
           STOP RUN.
