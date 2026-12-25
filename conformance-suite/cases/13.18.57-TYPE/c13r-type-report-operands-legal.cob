      *>--- conformance-case
      *> id: c13r-type-report-operands-legal
      *> rules: [2002-SR-13.16.55.2-10, 2014-SR-13.18.57.2-10,
      *>     SR-13.18.57.3-10, 2002-SR-13.16.55.2-11,
      *>     2014-SR-13.18.57.2-11, SR-13.18.57.3-11,
      *>    2002-SR-13.16.55.2-14, 2014-SR-13.18.57.2-14,
      *>    SR-13.18.57.3-14]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The nearest legal form of the report TYPE operand rules whose
      *> violations are the flagged tests c13r-type-report-operand-*:
      *> each of those is this report with the marked line changed. The
      *> line holds the report description entry and the group entry, the
      *> two places these rules relate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RROPL.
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
       RD  R1 CONTROLS ARE CX(1:3) CY. 01 TYPE CH CY LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "H".
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
