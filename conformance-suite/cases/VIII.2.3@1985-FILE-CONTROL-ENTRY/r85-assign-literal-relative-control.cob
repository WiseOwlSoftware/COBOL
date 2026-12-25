      *>--- conformance-case
      *> id: r85-assign-literal-relative-control
      *> rules: [1985-SR-VIII.2.3.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VIII.2.3.3 SR3: "Literal-1 must be a nonnumeric literal
      *> and must not be a figurative constant." The program without
      *> the violation; the control of
      *> w85_pb7175_assign_figurative_relative.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85BNC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85BNC1.DAT"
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
