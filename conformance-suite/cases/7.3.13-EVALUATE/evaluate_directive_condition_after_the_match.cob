      *>--- conformance-case
      *> id: evaluate_directive_condition_after_the_match
      *> rules: [SR-7.3.13.3-16, 2014-SR-7.3.10.2-16,
      *>    2002-SR-7.2.10.2-16]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> when-directive-condition-of-two-categories-after-the-match:
      *> the same program with a numeric literal in place of the
      *> alphanumeric one in the second WHEN phrase (§2023:7.3.13.3
      *> SR16). The first phrase is true, so its text alone is
      *> selected.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVCNDAFC.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 1
       >>EVALUATE TRUE
       >>WHEN V = 1
           DISPLAY "FIRST"
       >>WHEN V = 2
           DISPLAY "SECOND"
       >>END-EVALUATE
           STOP RUN.
