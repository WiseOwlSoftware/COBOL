      *>--- conformance-case
      *> id: 2014-SR-13_18_14_2-9-3
      *> rules: [2002-SR-13.16.14.2-9, 2014-SR-13.18.14.2-9,
      *>    SR-13.18.14.3-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: column-right-with-one-relative-operand-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.3 SR9 (§2002:13.16.14.2 SR9, §2014:13.18.14.2
      *> SR9): "If LEFT, CENTER, or RIGHT is specified, all the
      *> operands shall be absolute." The first operand of the marked
      *> line is absolute and the second is relative, so the rule is
      *> broken by one operand of the two.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "r.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 20 COLUMNS.
       01  D1 TYPE DE.
           03  LINE PLUS 1.
<<             05  COLUMNS RIGHT 5 PLUS 2 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
