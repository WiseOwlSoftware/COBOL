      *>--- conformance-case
      *> id: w85_pb7175_assign_figurative_indexed
      *> rules: [1985-SR-IX.2.3.3-3,
      *>    2014-SR-12.4.4.2-4, 2002-SR-12.3.4.2-4, SR-12.4.5.2-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: r85-assign-literal-indexed-control
      *> source-format: fixed
      *>---
      *> §1985:IX.2.3.3 SR3: "Literal-1 must be a nonnumeric literal
      *> and must not be a figurative constant." The literal is the
      *> figurative constant SPACE.
      *> From 2002 the rule stands under ALL FORMATS: "Literal-1 shall
      *> be an alphanumeric literal", and no figurative constant
      *> (§2023:12.4.5.2 SR4, §2014:12.4.4.2 SR4, §2002:12.3.4.2 SR4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CNF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT F1 ASSIGN TO SPACE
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
