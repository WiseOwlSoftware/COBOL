      *>--- conformance-case
      *> id: multiple-column-later-operand-beyond-page-width
      *> rules: [2002-SR-13.16.14.2-6, 2014-SR-13.18.14.2-6,
      *>    SR-13.18.14.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: multiple-column-later-operand-beyond-page-width-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.3 SR6 (§2002:13.16.14.2 SR6, §2014:13.18.14.2
      *> SR6): "Neither integer-1 nor integer-2 shall exceed the page
      *> width." The page is 20 columns wide; the first two operands of
      *> the multiple COLUMN clause are inside it and the third is 21. A
      *> compiler that checks the first operand only accepts the
      *> program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLMULW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "colmulw.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       REPORT SECTION.
       RD  RP PAGE LIMIT IS 10 LINES 20 COLUMNS.
       01  DL TYPE DE LINE PLUS 1.
<<         03  COLUMNS 1 5 21 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
