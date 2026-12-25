      *>--- conformance-case
      *> id: c13r-type-report-operands-85-legal
      *> rules: [2002-SR-13.16.55.2-10, 2014-SR-13.18.57.2-10,
      *>     SR-13.18.57.3-10, 1985-SR-XIII.3.20.3-4]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The nearest legal form of the report TYPE operand rule whose
      *> violations are the flagged tests
      *> c13r-type-report-operand-*not-a-control-flagged: each of those
      *> is this report with one operand missing from the CONTROL clause,
      *> the marked line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RROPL8.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13rrty.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  CX PIC X(6) VALUE "A".
       01  CY PIC X VALUE "B".
       01  CZ PIC X VALUE "C".
       01  K PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL CX CY.
       01  TYPE CH CX LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "X".
       01  TYPE CF FINAL LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "F".
       01  TYPE CH CY LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "H".
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
