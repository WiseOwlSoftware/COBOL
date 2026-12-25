      *>--- conformance-case
      *> id: const-exponent-in-the-expression
      *> rules: [2002-SR-13.9.2-7, 2014-SR-13.10.2-7, SR-13.10.3-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: const-exponent-in-the-expression-ok
      *> source-format: fixed
      *>---
      *> §2023:13.10.3 SR7 (§2002:13.9.2 SR7): the arithmetic expression is
      *> formed as a compile-time arithmetic expression, which shall not
      *> have exponentiation. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNEXPO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  K CONSTANT AS 2 ** 3.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
