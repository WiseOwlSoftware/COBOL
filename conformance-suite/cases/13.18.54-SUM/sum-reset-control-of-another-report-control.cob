      *>--- conformance-case
      *> id: sum-reset-control-of-another-report-control
      *> rules: [SR-13.18.54.3-8, 2014-SR-13.18.54.2-8,
      *>    2002-SR-13.16.52.2-7, 1985-SR-XIII.3.19.3-4]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of sum-reset-control-of-another-report: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1022CC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M1022CC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R1 R2.
       WORKING-STORAGE SECTION.
       01  K1 PIC X VALUE "A".
       01  K2 PIC X VALUE "B".
       01  WS-A PIC 99 VALUE 7.
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL K1.
       01  D1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE WS-A.
       01  TYPE CF K1 LINE PLUS 1.
           02  COLUMN 1 PIC 999 SUM WS-A RESET ON FINAL.
       RD  R2 CONTROL IS K2.
       01  D2 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE WS-A.
       01  TYPE CF K2 LINE PLUS 1.
           02  COLUMN 1 PIC 999 SUM WS-A.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
