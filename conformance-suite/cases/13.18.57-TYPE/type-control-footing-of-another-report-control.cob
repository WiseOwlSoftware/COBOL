      *>--- conformance-case
      *> id: type-control-footing-of-another-report-control
      *> rules: [2002-SR-13.16.55.2-10, 2014-SR-13.18.57.2-10,
      *>    SR-13.18.57.3-10, 1985-SR-XIII.3.20.3-4]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of type-control-footing-of-another-report: the
      *> same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1022DC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M1022DC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R1 R2.
       WORKING-STORAGE SECTION.
       01  K1 PIC X VALUE "A".
       01  K2 PIC X VALUE "B".
       REPORT SECTION.
       RD  R1 CONTROL IS K1.
       01  D1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  TYPE CF K1 LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "F".
       RD  R2 CONTROL IS K2.
       01  D2 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  TYPE CF K2 LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
