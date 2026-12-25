      *>--- conformance-case
      *> id: g85-assign-to-numeric-literal-control
      *> rules: [2014-SR-12.4.4.2-4, SR-12.4.5.2-4, 2002-SR-12.3.4.2-4,
      *>    1985-SR-VII.2.3.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of g85-assign-to-numeric-literal:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021L43BK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "S021L43BK".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
