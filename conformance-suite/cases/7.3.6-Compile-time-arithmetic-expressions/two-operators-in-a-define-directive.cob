      *>--- conformance-case
      *> id: two-operators-in-a-define-directive
      *> rules: [SR-7.3.6.2-1, 2014-SR-7.3.5.1-1, 2002-SR-7.2.5.1-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: two_operands_in_a_define_directive
      *> source-format: fixed
      *>---
      *> §2023:7.3.6.2 SR1 (§2014:7.3.5.1, §2002:7.2.5.1): "Compile-time
      *> arithmetic expressions shall be formed in accordance with 8.8.1,
      *> Arithmetic expressions". There a binary operator is followed by
      *> an operand, a unary operator or a left parenthesis; the marked
      *> expression has two binary operators together.
      *> Fails if the directive takes what it can read of the expression
      *> and reports nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTTWOP.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>DEFINE V AS 2 + * 3
       >>IF V = 5
           DISPLAY "FIVE"
       >>END-IF
           STOP RUN.
