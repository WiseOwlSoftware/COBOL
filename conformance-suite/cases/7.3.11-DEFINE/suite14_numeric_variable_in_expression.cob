      *>--- conformance-case
      *> id: suite14_numeric_variable_in_expression
      *> rules: [GR-7.3.11.4-1, 2014-GR-7.3.9.3-1, 2002-GR-7.2.9.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:7.3.9.3 GR1: "where a literal of the category associated
      *> with the name is permitted"
      *> A numeric compilation variable stands in an arithmetic
      *> expression, where a numeric literal is permitted. The control
      *> of the case with an alphanumeric one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1RMYOLB.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE W AS 5
       >>DEFINE V AS W + 1
       >>IF V = 6
           DISPLAY "SIX"
       >>ELSE
           DISPLAY "OTHER"
       >>END-IF
           STOP RUN.
