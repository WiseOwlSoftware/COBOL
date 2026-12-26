      *>--- conformance-case
      *> id: assign-all-literal-indexed-85
      *> rules: [1985-SR-IX.2.3.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-assign-literal-indexed-control
      *> source-format: fixed
      *>---
      *> §1985:IX.2.3.3 SR3: "Literal-1 must be a nonnumeric literal
      *> and must not be a figurative constant." The literal is the
      *> figurative constant ALL literal, not SPACE as in its twin.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CNA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT F1 ASSIGN TO ALL "A"
               ORGANIZATION IS INDEXED
               RECORD KEY IS F1-K.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05  F1-K PIC X(2).
           05  F1-V PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
