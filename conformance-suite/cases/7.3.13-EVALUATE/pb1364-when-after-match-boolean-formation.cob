      *>--- conformance-case
      *> id: pb1364-when-after-match-boolean-formation
      *> rules: [SR-7.3.13.3-15, 2014-SR-7.3.10.2-15,
      *>    2002-SR-7.2.10.2-15]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: evaluate_directive_boolean_after_the_match
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR15: "Boolean-expression-1 and
      *> boolean-expression-2 shall be formed in accordance with 7.3.7,
      *> Compile-time boolean expressions", which allows boolean
      *> literals alone. One operand on the marked line is numeric. The
      *> WHEN phrase before it is already true. The rule is the same in
      *> 2014 and 2002.
      *> Fails if the marked line is accepted in silence, as by a
      *> compiler that reads the expression of a WHEN phrase only while
      *> no phrase has matched.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1364N08.
       PROCEDURE DIVISION.
       MAIN-P.
       >>EVALUATE B"1"
       >>WHEN B"1"
           DISPLAY "FIRST"
<<     >>WHEN B"1" B-AND 1
           DISPLAY "SECOND"
       >>END-EVALUATE
           STOP RUN.
