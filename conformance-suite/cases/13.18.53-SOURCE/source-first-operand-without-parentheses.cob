      *>--- conformance-case
      *> id: source-first-operand-without-parentheses
      *> rules: [SR-13.18.53.3-7, 2014-SR-13.18.53.2-7,
      *>    2002-SR-13.16.51.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: source_operands_each_in_parentheses
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.53.3 SR7 (§2014:13.18.53.2 SR7, §2002:13.16.51.2
      *> SR7): "If the SOURCE clause has more than one operand of which
      *> at least one is an arithmetic-expression, each operand shall be
      *> enclosed in parentheses." The second operand, (M + 1), is the
      *> arithmetic expression and has its parentheses. The first one is
      *> the identifier N (1), an element of the table N: its
      *> parentheses are those of its subscript, and it is not enclosed
      *> in any.
      *> Fails if only an expression as the first operand makes the
      *> parentheses necessary.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCPAR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "srcparen.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  TAB VALUE "005006".
           05  N PIC 9(3) OCCURS 2 TIMES.
       01  M PIC 9(3) VALUE 6.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMNS ARE 1 5 PIC 9(3)
<<             SOURCES ARE N (1) (M + 1).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE RPT
           DISPLAY "OK"
           STOP RUN.
