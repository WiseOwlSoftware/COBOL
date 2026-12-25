      *>--- conformance-case
      *> id: c13r-type-report-operand-heading-omitted-flagged
      *> rules: [2002-SR-13.16.55.2-11, 2014-SR-13.18.57.2-11,
      *>     SR-13.18.57.3-11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-type-report-operands-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.3 SR11 "Following CONTROL HEADING or CONTROL
      *> FOOTING, data-name-1, data-name-2, or FINAL may be omitted only
      *> if the CONTROL clause in the corresponding report description
      *> entry contains exactly one operand."
      *> The CONTROL clause has two operands and CONTROL HEADING names
      *> none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RRHO.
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
<<     RD  R1 CONTROLS ARE CX(1:3) CY. 01 TYPE CH LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "H".
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
