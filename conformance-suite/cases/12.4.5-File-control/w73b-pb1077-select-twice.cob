      *>--- conformance-case
      *> id: w73b-pb1077-select-twice
      *> rules: [2014-SR-12.4.4.2-2, 2002-SR-12.3.4.2-2, SR-12.4.5.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: select_in_a_function_and_in_a_program
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.2 SR2 (§2014:12.4.4.2 SR2 and §2002:12.3.4.2 SR2
      *> the same): "A given file-name may be specified in only one
      *> SELECT clause within a factory, function, object, or program."
      *> The program selects F1 twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73BSR2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "w73b_a1.dat".
<<         SELECT F1 ASSIGN TO "w73b_b1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       PROCEDURE DIVISION.
           OPEN OUTPUT F1.
           MOVE "X" TO R1.
           WRITE R1.
           CLOSE F1.
           STOP RUN.
