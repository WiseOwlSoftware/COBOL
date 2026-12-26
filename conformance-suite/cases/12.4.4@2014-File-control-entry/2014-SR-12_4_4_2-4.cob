      *>--- conformance-case
      *> id: 2014-SR-12_4_4_2-4
      *> rules: [2014-SR-12.4.4.2-4, SR-12.4.5.2-4,
      *>    2002-SR-12.3.4.2-4, 1985-SR-VII.2.3.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2014-SR-12_4_4_2-4-3-control
      *> source-format: fixed
      *>---
      *> §1985:VII.2.3.3 SR3: "Literal-1 must be a nonnumeric literal
      *> and must not be a figurative constant." (§2002:12.3.4.2 SR4,
      *> §2014:12.4.4.2 SR4 and §2023:12.4.5.2 SR4 have the same
      *> rule.) ALL "A" is a figurative constant that contains a
      *> nonnumeric literal. Fails if only the figurative constants of
      *> one word are refused, and ALL "A" is taken for "A".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021L41.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT F1 ASSIGN TO ALL "A".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
