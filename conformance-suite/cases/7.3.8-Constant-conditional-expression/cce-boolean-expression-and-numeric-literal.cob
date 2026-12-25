      *>--- conformance-case
      *> id: cce-boolean-expression-and-numeric-literal
      *> rules: [SR-7.3.8.2-1, 2002-SR-7.2.7.1-1, 2014-SR-7.3.7.1-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: cce_boolean_operands
      *> source-format: fixed
      *>---
      *> §2023:7.3.8.2 SR1 (§2014:7.3.7.1, §2002:7.2.7.1): "A boolean
      *> expression is of the category boolean." The other operand is a
      *> numeric literal.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTBO.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>IF B"1" B-AND B"0" = 0
           DISPLAY "ZERO"
       >>ELSE
           DISPLAY "NOT ZERO"
       >>END-IF
           STOP RUN.
