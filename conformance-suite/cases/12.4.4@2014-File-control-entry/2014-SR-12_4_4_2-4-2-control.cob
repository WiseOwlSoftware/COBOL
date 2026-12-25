      *>--- conformance-case
      *> id: 2014-SR-12_4_4_2-4-2-control
      *> rules: [2014-SR-12.4.4.2-4, SR-12.4.5.2-4, 2002-SR-12.3.4.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_4_4_2-4-2:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021L42K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "s021.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
