      *>--- conformance-case
      *> id: column-center-with-a-relative-operand
      *> rules: [2002-SR-13.16.14.2-9, 2014-SR-13.18.14.2-9,
      *>    SR-13.18.14.3-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: column-center-with-a-relative-operand-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.3 SR9 (§2002:13.16.14.2 SR9, §2014:13.18.14.2
      *> SR9): "If LEFT, CENTER, or RIGHT is specified, all the
      *> operands shall be absolute." The operand of the marked line is
      *> relative, with CENTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLRELC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "colrel.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 40 COLUMNS.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "A".
<<         03  COLUMN CENTER PLUS 12 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
