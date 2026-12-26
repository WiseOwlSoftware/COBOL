      *>--- conformance-case
      *> id: usage-comp-on-a-report-group-85-control
      *> rules: [1985-SR-XIII.3.21.3-3]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of usage-comp-on-a-report-group-85: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1022EC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M1022EC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DE LINE PLUS 1 USAGE IS DISPLAY.
           02  COLUMN 1 PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
