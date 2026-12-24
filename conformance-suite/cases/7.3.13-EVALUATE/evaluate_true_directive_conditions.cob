      *>--- conformance-case
      *> id: evaluate_true_directive_conditions
      *> rules: [SR-7.3.13.3-16, 2014-SR-7.3.10.2-16,
      *>    2002-SR-7.2.10.2-16]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR16 with §2023:7.3.8.2 SR1: each condition
      *> compares operands of one category.
      *> The control of when-directive-condition-of-two-categories.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVTRUE.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 1
       >>EVALUATE TRUE
       >>WHEN V = 2
           DISPLAY "V TWO"
       >>WHEN V = 1
           DISPLAY "V ONE"
       >>END-EVALUATE
           STOP RUN.
