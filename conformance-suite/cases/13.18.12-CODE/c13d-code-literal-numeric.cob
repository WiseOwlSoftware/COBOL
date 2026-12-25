      *>--- conformance-case
      *> id: c13d-code-literal-numeric
      *> rules: [SR-13.18.12.3-1, 2014-SR-13.18.12.2-1,
      *>     2002-SR-13.16.12.2-1, 1985-SR-XIII.3.6.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-code-literal-numeric-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.12.3 SR1: literal-1 of the CODE clause shall be
      *> an alphanumeric literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D521.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d521.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
<<     RD  R1 CODE 12.
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
