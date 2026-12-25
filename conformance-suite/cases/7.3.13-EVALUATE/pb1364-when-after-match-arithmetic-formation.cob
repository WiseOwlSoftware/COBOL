      *>--- conformance-case
      *> id: pb1364-when-after-match-arithmetic-formation
      *> rules: [SR-7.3.13.3-14, 2014-SR-7.3.10.2-14,
      *>    2002-SR-7.2.10.2-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: evaluate_directive_arithmetic_after_the_match
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR14: "Arithmetic-expression-1,
      *> arithmetic-expression-2, and arithmetic-expression-3 shall be
      *> formed in accordance with 7.3.6, Compile-time arithmetic
      *> expressions", which allows no exponentiation. The WHEN phrase
      *> before it is already true. The rule is the same in 2014 and
      *> 2002.
      *> Fails if the marked line is accepted in silence, as by a
      *> compiler that reads the expression of a WHEN phrase only while
      *> no phrase has matched.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1364N07.
       PROCEDURE DIVISION.
       MAIN-P.
       >>EVALUATE 1
       >>WHEN 1
           DISPLAY "FIRST"
<<     >>WHEN 2 ** 3
           DISPLAY "SECOND"
       >>END-EVALUATE
           STOP RUN.
