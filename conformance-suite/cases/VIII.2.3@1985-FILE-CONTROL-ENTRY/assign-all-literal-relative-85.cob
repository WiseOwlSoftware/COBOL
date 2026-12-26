      *>--- conformance-case
      *> id: assign-all-literal-relative-85
      *> rules: [1985-SR-VIII.2.3.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-assign-literal-relative-control
      *> source-format: fixed
      *>---
      *> §1985:VIII.2.3.3 SR3: "Literal-1 must be a nonnumeric literal
      *> and must not be a figurative constant." The literal is the
      *> figurative constant ALL literal, not SPACE as in its twin.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85BNA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT F1 ASSIGN TO ALL "A"
               ORGANIZATION IS RELATIVE.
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
