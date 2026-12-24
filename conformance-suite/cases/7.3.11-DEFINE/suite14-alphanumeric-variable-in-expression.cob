      *>--- conformance-case
      *> id: suite14-alphanumeric-variable-in-expression
      *> rules: [GR-7.3.11.4-1, 2014-GR-7.3.9.3-1, 2002-GR-7.2.9.3-1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "A requirement on
      *>    the source text, stated among the general rules"}
      *> control: suite14_numeric_variable_in_expression
      *> source-format: fixed
      *>---
      *> §2014:7.3.9.3 GR1: "where a literal of the category associated
      *> with the name is permitted"
      *> The compilation variable references an alphanumeric literal and
      *> stands in an arithmetic expression, where only a numeric
      *> literal is permitted.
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
