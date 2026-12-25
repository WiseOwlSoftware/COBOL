      *>--- conformance-case
      *> id: pb7872-source-rounded-operands-parens
      *> rules: [SR-13.18.53.3-5, SR-13.18.53.3-7,
      *>     2002-SR-13.16.51.2-5, 2002-SR-13.16.51.2-7,
      *>     2014-SR-13.18.53.2-5, 2014-SR-13.18.53.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7872_source_rounded_operands_parens
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB7872. §2023:13.18.53.3 SR5 (§2002:13.16.51.2 SR5,
      *> §2014:13.18.53.2 SR5): "If identifier-1 is specified with the
      *> ROUNDED phrase, it is considered to be an
      *> arithmetic-expression." SR7 (SR7 at each edition): "If the
      *> SOURCE clause has more than one operand of which at least one
      *> is an arithmetic-expression, each operand shall be enclosed in
      *> parentheses." SOURCES ARE WA WB ROUNDED: the phrase makes both
      *> identifiers arithmetic-expressions, and neither is in
      *> parentheses. REFUSED. The control is
      *> pb7872_source_rounded_operands_parens.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7872B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb7872b.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC 9V99 VALUE 1.55.
       01  WB PIC 9V99 VALUE 2.55.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D1 TYPE DE LINE PLUS 1.
<<         03  COLUMNS ARE 1 5 PIC 9(3) SOURCES ARE WA WB ROUNDED.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE RPT
           DISPLAY "OK"
           STOP RUN.
