      *>--- conformance-case
      *> id: suite14-alphanumeric-variable-in-expression
      *> rules: [SR-7.3.6.2-1, 2014-SR-7.3.5.1-1, 2002-SR-7.2.5.1-1,
      *>    GR-7.3.11.4-1, 2014-GR-7.3.9.3-1, 2002-GR-7.2.9.3-1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "A syntax rule of
      *>    compile-time arithmetic expressions, SR1 b in each edition"}
      *> control: suite14_numeric_variable_in_expression
      *> source-format: fixed
      *>---
      *> §2014:7.3.5.1 SR1b: "All operands shall be fixed-point numeric
      *> literals or arithmetic expressions in which all operands are
      *> fixed-point numeric literals."
      *> The compilation variable references an alphanumeric literal and
      *> is an operand of an arithmetic expression.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1G570GK.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE W AS "5"
<<     >>DEFINE V AS W + 1
       >>IF V = 6
           DISPLAY "SIX"
       >>ELSE
           DISPLAY "OTHER"
       >>END-IF
           STOP RUN.
