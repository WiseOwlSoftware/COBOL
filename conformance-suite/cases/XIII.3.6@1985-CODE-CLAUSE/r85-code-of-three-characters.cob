      *>--- conformance-case
      *> id: r85-code-of-three-characters
      *> rules: [1985-SR-XIII.3.6.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-code-of-three-characters-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.6.3 SR1: "Literal-1 must be a two-character
      *> nonnumeric literal." The literal of the CODE clause has three
      *> characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7H01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R7ERPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1
<<         CODE "ABC"
           PAGE LIMIT 30 LINES.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
