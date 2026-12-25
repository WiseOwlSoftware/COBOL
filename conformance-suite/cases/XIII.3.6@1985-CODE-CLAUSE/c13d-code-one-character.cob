      *>--- conformance-case
      *> id: c13d-code-one-character
      *> rules: [1985-SR-XIII.3.6.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: c13d-code-one-character-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.6.3 SR1: literal-1 must be a two-character
      *> literal. "A" has one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D464.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d464.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
<<     RD  R1 CODE "A"
           PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
