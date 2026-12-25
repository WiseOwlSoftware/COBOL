      *>--- conformance-case
      *> id: c13r-type-report-operand-final-not-a-control-flagged
      *> rules: [2002-SR-13.16.55.2-10, 2014-SR-13.18.57.2-10,
      *>     SR-13.18.57.3-10, 1985-SR-XIII.3.20.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13r-type-report-operands-85-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.3 SR10 "Each data-name-1, data-name-2, and FINAL,
      *> if specified, shall be the same as one of the operands of the
      *> CONTROL clause of the corresponding report description entry."
      *> CONTROL FOOTING names FINAL, which is no operand of the CONTROL
      *> clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RRFI.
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
<<     RD  R1 CONTROLS ARE CX CY.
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
