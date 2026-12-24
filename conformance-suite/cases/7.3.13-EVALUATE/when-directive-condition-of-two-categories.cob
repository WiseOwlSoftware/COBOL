      *>--- conformance-case
      *> id: when-directive-condition-of-two-categories
      *> rules: [SR-7.3.13.3-16, 2014-SR-7.3.10.2-16,
      *>    2002-SR-7.2.10.2-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: evaluate_true_directive_conditions
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR16: "Constant-conditional-expression-1 shall
      *> be formed in accordance with 7.3.8, Constant conditional
      *> expression", whose operands are of the same category. V is
      *> numeric.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVTRUE.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 1
       >>EVALUATE TRUE
<<     >>WHEN V = "2"
           DISPLAY "V TWO"
       >>WHEN V = 1
           DISPLAY "V ONE"
       >>END-EVALUATE
           STOP RUN.
