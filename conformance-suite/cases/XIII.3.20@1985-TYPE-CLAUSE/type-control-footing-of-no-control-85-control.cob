      *>--- conformance-case
      *> id: type-control-footing-of-no-control-85-control
      *> rules: [1985-SR-XIII.3.20.3-4]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> type-control-footing-of-no-control-85:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPCFNCC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "TYPCFNCC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  CX PIC X VALUE "A".
       01  CY PIC X VALUE "B".
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL CX CY.
       01  TYPE CH CY LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "H".
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
       01  TYPE CF CX LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "X".
       01  TYPE CF FINAL LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
