      *>--- conformance-case
      *> id: r85-code-of-three-characters-control
      *> rules: [1985-SR-XIII.3.6.3-1]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of r85-code-of-three-characters: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7H01C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R7ERPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1
           CODE "AB"
           PAGE LIMIT 30 LINES.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
