      *>--- conformance-case
      *> id: evaluate_directive_arithmetic_after_the_match
      *> rules: [SR-7.3.13.3-14, 2014-SR-7.3.10.2-14,
      *>    2002-SR-7.2.10.2-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1364-when-after-match-arithmetic-formation:
      *> the same program with a multiplication in the second WHEN
      *> phrase (§2023:7.3.13.3 SR14). The first phrase is true, so its
      *> text alone is selected.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1364N07C.
       PROCEDURE DIVISION.
       MAIN-P.
       >>EVALUATE 1
       >>WHEN 1
           DISPLAY "FIRST"
       >>WHEN 2 * 3
           DISPLAY "SECOND"
       >>END-EVALUATE
           STOP RUN.
