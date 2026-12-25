      *>--- conformance-case
      *> id: code-literal-national-ok
      *> rules: [2002-SR-13.16.12.2-1, 2014-SR-13.18.12.2-1,
      *>    SR-13.18.12.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of code-literal-national: the literal of the CODE
      *> clause is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODELNAT-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "codelnat.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 CODE "AB".
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
