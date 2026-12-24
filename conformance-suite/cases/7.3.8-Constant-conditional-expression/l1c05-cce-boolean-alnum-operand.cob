      *>--- conformance-case
      *> id: l1c05-cce-boolean-alnum-operand
      *> rules: [SR-7.3.7.2-1, 2014-SR-7.3.6.1-1, 2002-SR-7.2.6.1-1,
      *>    SR-7.3.8.2-3, 2014-SR-7.3.7.1-3, 2002-SR-7.2.7.1-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: cce_boolean_operands
      *> source-format: fixed
      *>---
      *> §2023:7.3.7.2 SR1, §2014:7.3.6.1 SR1 and §2002:7.2.6.1 SR1:
      *> "all operands shall be boolean literals or boolean expressions
      *> in which all operands are boolean literals." §2023:7.3.8.2 SR3
      *> and its like in 2014 and 2002 hold a constant conditional
      *> expression to that.
      *> The second operand on the marked line is an alphanumeric
      *> literal.
      *> Fails if the line is accepted in silence, "0" taken for B"0".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTBO.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>IF B"1" B-AND "0" = B"0"
           DISPLAY "ZERO"
       >>ELSE
           DISPLAY "NOT ZERO"
       >>END-IF
           STOP RUN.
