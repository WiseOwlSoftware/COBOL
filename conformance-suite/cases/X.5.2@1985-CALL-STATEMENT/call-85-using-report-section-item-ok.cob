      *>--- conformance-case
      *> id: call-85-using-report-section-item-ok
      *> rules: [1985-SR-X.5.2.3-3]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of call-85-using-report-section-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALRS-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "CALRS-C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL PAGE LIMIT 20 LINES.
       01  DL TYPE DE LINE PLUS 1.
           02 COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       01  TYPE CF FINAL LINE PLUS 1.
           02 SC-TOT COLUMN 1 PIC 9(3) SUM WS-AMT.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "NOTHERE" USING WS-AMT
               ON OVERFLOW DISPLAY "NONE".
           STOP RUN.
