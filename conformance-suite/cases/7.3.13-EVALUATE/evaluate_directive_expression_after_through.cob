      *>--- conformance-case
      *> id: evaluate_directive_expression_after_through
      *> rules: [SR-7.3.13.3-14, 2014-SR-7.3.10.2-14,
      *>    2002-SR-7.2.10.2-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR14 (§2014:7.3.10.2, §2002:7.2.10.2):
      *> "Arithmetic-expression-1, arithmetic-expression-2, and
      *> arithmetic-expression-3 shall be formed in accordance with" the
      *> rules for compile-time arithmetic expressions.
      *> Arithmetic-expression-3, after THROUGH, has a multiplication; 5
      *> lies from 1 through 6.
      *> The control of
      *> exponentiation-after-through-in-a-when-directive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVTHIRD.
       PROCEDURE DIVISION.
       MAIN-P.
       >>EVALUATE 5
       >>WHEN 1 THROUGH 2 * 3
           DISPLAY "IN THE RANGE"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
           STOP RUN.
