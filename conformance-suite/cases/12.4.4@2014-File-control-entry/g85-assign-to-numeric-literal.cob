      *>--- conformance-case
      *> id: g85-assign-to-numeric-literal
      *> rules: [2014-SR-12.4.4.2-4, SR-12.4.5.2-4, 2002-SR-12.3.4.2-4,
      *>    1985-SR-VII.2.3.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: g85-assign-to-numeric-literal-control
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.2 SR4 - "Literal-1 shall be an alphanumeric
      *> literal": the literal 5 is numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021L43B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT F1 ASSIGN TO 5.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
