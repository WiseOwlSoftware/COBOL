      *>--- conformance-case
      *> id: multiple-line-later-operand-beyond-page-limit
      *> rules: [2002-SR-13.16.33.2-3, 2014-SR-13.18.35.2-3,
      *>    SR-13.18.35.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: multiple-line-later-operand-beyond-page-limit-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR3 (§2002:13.16.33.2 SR3, §2014:13.18.35.2
      *> SR3): "Neither integer-1 nor integer-2 shall exceed the page
      *> limit". The page limit is 20; the first operand of the multiple
      *> LINE clause is 5 and the second 21. A compiler that checks the
      *> first operand only accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINMULP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "linmulp.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  DL TYPE DE.
<<         03  LINES ARE 5 21.
               05  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
