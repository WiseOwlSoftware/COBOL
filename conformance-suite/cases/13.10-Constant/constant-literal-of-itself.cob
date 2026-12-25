      *>--- conformance-case
      *> id: constant-literal-of-itself
      *> rules: [2002-SR-13.9.2-5, 2014-SR-13.10.2-5, SR-13.10.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: constant-literal-of-itself-ok
      *> source-format: fixed
      *>---
      *> §2023:13.10.3 SR5 (§2014:13.10.2 SR5 and §2002:13.9.2 SR5 the
      *> same): neither the value of literal-1 nor that of a literal of
      *> arithmetic-expression-1 "shall be dependent, directly or
      *> indirectly, upon the value of constant-name-1". Literal-1 is
      *> an alphanumeric concatenation expression, one of whose
      *> literals is the constant itself. Fails if it is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ACLI0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  K CONSTANT AS "A" & K.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
