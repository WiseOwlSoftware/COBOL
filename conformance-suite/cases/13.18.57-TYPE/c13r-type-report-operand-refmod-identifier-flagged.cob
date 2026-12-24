      *>--- conformance-case
      *> id: c13r-type-report-operand-refmod-identifier-flagged
      *> rules: [2002-SR-13.16.55.2-10, 2014-SR-13.18.57.2-10,
      *>     SR-13.18.57.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-type-report-operands-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.3 SR10 "If data-name-1 or data-name-2 is
      *> reference-modified, leftmost-position and length shall be
      *> integer literals."
      *> The leftmost position is a data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RRID.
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
<<     RD  R1 CONTROLS ARE CX(1:3) CY. 01 TYPE CF CX(K:3) LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "H".
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
