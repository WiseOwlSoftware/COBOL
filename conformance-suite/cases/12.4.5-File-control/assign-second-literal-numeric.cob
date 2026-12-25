      *>--- conformance-case
      *> id: assign-second-literal-numeric
      *> rules: [SR-12.4.5.2-4, 2014-SR-12.4.4.2-4,
      *>    2002-SR-12.3.4.2-4, 1985-SR-VII.2.3.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2014-SR-12_4_4_2-4-3-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.2 SR4: "Literal-1 shall be an alphanumeric
      *> literal". The general format of the ASSIGN clause repeats the
      *> operand. The first literal is alphanumeric and the second one
      *> numeric. Fails if only the first is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ASGLIT2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT F1 ASSIGN TO "asglit2.dat" 5.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
