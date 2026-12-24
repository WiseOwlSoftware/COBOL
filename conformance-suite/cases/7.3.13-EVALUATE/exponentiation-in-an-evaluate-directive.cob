      *>--- conformance-case
      *> id: exponentiation-in-an-evaluate-directive
      *> rules: [SR-7.3.13.3-14, 2014-SR-7.3.10.2-14,
      *>    2002-SR-7.2.10.2-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: evaluate_directive_each_phrase_on_its_line
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR14: "Arithmetic-expression-1,
      *> arithmetic-expression-2, and arithmetic-expression-3 shall be
      *> formed in accordance with 7.3.6, Compile-time arithmetic
      *> expressions", which allows no exponentiation.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVLINES.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>EVALUATE 2 ** 1
       >>WHEN 3 THROUGH 4
           DISPLAY "MORE"
       >>WHEN 2
           DISPLAY "TWO"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
           STOP RUN.
