      *>--- conformance-case
      *> id: numeric-operand-in-a-boolean-subject
      *> rules: [SR-7.3.13.3-15, 2014-SR-7.3.10.2-15,
      *>    2002-SR-7.2.10.2-15]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: evaluate_directive_boolean_operands
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR15: "Boolean-expression-1 and
      *> boolean-expression-2 shall be formed in accordance with 7.3.7,
      *> Compile-time boolean expressions", which allows boolean
      *> literals alone. One operand on the marked line is numeric.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVBOOL.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>EVALUATE B"1" B-AND 1
       >>WHEN B"0"
           DISPLAY "ZERO"
       >>WHEN B"1" B-OR B"0"
           DISPLAY "ONE"
       >>END-EVALUATE
           STOP RUN.
