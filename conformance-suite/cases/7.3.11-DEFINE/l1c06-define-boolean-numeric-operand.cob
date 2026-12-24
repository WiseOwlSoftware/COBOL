      *>--- conformance-case
      *> id: l1c06-define-boolean-numeric-operand
      *> rules: [SR-7.3.7.2-1, SR-7.3.11.3-4]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: define_boolean_operands
      *> source-format: fixed
      *>---
      *> §2023:7.3.11.3 SR4 forms the boolean expression of a DEFINE
      *> directive by §2023:7.3.7.2, whose SR1 says "all operands shall
      *> be boolean literals or boolean expressions in which all
      *> operands are boolean literals." The second operand on the
      *> marked line is a numeric literal.
      *> Fails if the line is accepted in silence, 0 taken for B"0".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTBO.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>DEFINE BX AS B"1" B-AND 0
       >>IF BX = B"0"
           DISPLAY "ZERO"
       >>ELSE
           DISPLAY "NOT ZERO"
       >>END-IF
           STOP RUN.
