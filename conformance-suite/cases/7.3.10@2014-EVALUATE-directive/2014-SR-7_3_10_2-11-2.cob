      *>--- conformance-case
      *> id: 2014-SR-7_3_10_2-11-2
      *> rules: [2014-SR-7.3.10.2-11, 2002-SR-7.2.10.2-11,
      *>    SR-7.3.13.3-11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-7_3_10_2-11-2-control
      *> source-format: fixed
      *>---
      *> §2014:7.3.10.2 SR11 (§2002:7.2.10.2 SR11, §2023:7.3.13.3
      *> SR11): "All operands of one EVALUATE directive shall be of
      *> the same category. For this rule, an arithmetic expression is
      *> of category numeric and a boolean expression is of category
      *> boolean." The subject is boolean, and the object on the
      *> marked line is numeric. Fails if a boolean literal is taken
      *> for a numeric one, so that B"1" is compared with 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G7EVBN.
       PROCEDURE DIVISION.
       MAIN-P.
       >>EVALUATE B"1"
<<     >>WHEN 1
           DISPLAY "ONE"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
           STOP RUN.
