      *>--- conformance-case
      *> id: 2014-SR-12_4_4_2-4-4
      *> rules: [SR-12.4.5.2-4, 2014-SR-12.4.4.2-4,
      *>    2002-SR-12.3.4.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g85-assign-to-numeric-literal-control
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.2 SR4 (§2002:12.3.4.2 SR4, §2023:12.4.5.2 SR4):
      *> "Literal-1 shall be an alphanumeric literal". The literal of
      *> the ASSIGN clause is national. Fails if numeric literals alone
      *> are refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021L44.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT F1 ASSIGN TO N"s021.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
