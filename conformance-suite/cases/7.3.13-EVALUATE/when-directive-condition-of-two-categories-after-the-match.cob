      *>--- conformance-case
      *> id: when-directive-condition-of-two-categories-after-the-match
      *> rules: [SR-7.3.13.3-16, 2014-SR-7.3.10.2-16,
      *>    2002-SR-7.2.10.2-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: evaluate_directive_condition_after_the_match
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR16: "Constant-conditional-expression-1 shall
      *> be formed in accordance with 7.3.8, Constant conditional
      *> expression", whose operands are of the same category. V is
      *> numeric. The WHEN phrase before it is already true. The rule
      *> is the same in 2014 and 2002.
      *> Fails if the marked line is accepted in silence, as by a
      *> compiler that reads the expression of a WHEN phrase only while
      *> no phrase has matched.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVCNDAF.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 1
       >>EVALUATE TRUE
       >>WHEN V = 1
           DISPLAY "FIRST"
<<     >>WHEN V = "A"
           DISPLAY "SECOND"
       >>END-EVALUATE
           STOP RUN.
