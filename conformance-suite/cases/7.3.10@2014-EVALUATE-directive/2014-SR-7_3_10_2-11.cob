      *>--- conformance-case
      *> id: 2014-SR-7_3_10_2-11
      *> rules: [SR-7.3.13.3-11, 2014-SR-7.3.10.2-11,
      *>    2002-SR-7.2.10.2-11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: evaluate_directive_alphanumeric_operands
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR11 (§2014:7.3.10.2, §2002:7.2.10.2): "All
      *> operands of one EVALUATE directive shall be of the same
      *> category." The subject is alphanumeric, the object on the
      *> marked line national.
      *> Fails if the marked line is accepted in silence: a compiler
      *> that only tells numeric operands from the others.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALNUM.
       PROCEDURE DIVISION.
       MAIN-P.
       >>EVALUATE "B"
<<     >>WHEN N"A"
           DISPLAY "A"
       >>WHEN "B"
           DISPLAY "B"
       >>END-EVALUATE
           STOP RUN.
